// Prueba deko3d: dibuja una textura 8x8 usando simple.vert y simple.frag de mkxp-z.
#include <switch.h>
#include <deko3d.hpp>
#include <array>
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <cstring>

namespace {
constexpr uint32_t W = 1280, H = 720;

uint32_t align(uint32_t v, uint32_t a) { return (v + a - 1) & ~(a - 1); }

dk::UniqueMemBlock makeMem(dk::Device dev, uint32_t size, uint32_t flags) {
    return dk::MemBlockMaker{dev, align(size, DK_MEMBLOCK_ALIGNMENT)}.setFlags(flags).create();
}

bool loadShader(dk::Shader &shader, dk::MemBlock mem, uint32_t &offset, const char *path) {
    FILE *f = fopen(path, "rb");
    if (!f) return false;
    fseek(f, 0, SEEK_END);
    const uint32_t size = ftell(f);
    rewind(f);
    const bool ok = fread(static_cast<uint8_t *>(mem.getCpuAddr()) + offset, 1, size, f) == size;
    fclose(f);
    if (!ok) return false;
    dk::ShaderMaker{mem, offset}.initialize(shader);
    offset = align(offset + size, DK_SHADER_CODE_ALIGNMENT);
    return true;
}

struct Vertex { float x, y, u, v; };
}

int main() {
    if (R_FAILED(romfsInit())) return 1;

    dk::UniqueDevice dev = dk::DeviceMaker{}.create();

    // Framebuffers y swapchain
    dk::ImageLayout fbLayout;
    dk::ImageLayoutMaker{dev}
        .setFlags(DkImageFlags_UsageRender | DkImageFlags_UsagePresent | DkImageFlags_HwCompression)
        .setFormat(DkImageFormat_RGBA8_Unorm)
        .setDimensions(W, H)
        .initialize(fbLayout);
    const uint32_t fbSize = align(fbLayout.getSize(), fbLayout.getAlignment());
    dk::UniqueMemBlock fbMem = makeMem(dev, 2 * fbSize, DkMemBlockFlags_GpuCached | DkMemBlockFlags_Image);
    dk::Image fb[2];
    for (int i = 0; i < 2; i++) fb[i].initialize(fbLayout, fbMem, i * fbSize);
    std::array<DkImage const *, 2> images = {&fb[0], &fb[1]};

    // Memorias
    dk::UniqueMemBlock codeMem = makeMem(dev, 0x10000,
        DkMemBlockFlags_CpuUncached | DkMemBlockFlags_GpuCached | DkMemBlockFlags_Code);
    dk::UniqueMemBlock data = makeMem(dev, 0x10000, DkMemBlockFlags_CpuUncached | DkMemBlockFlags_GpuCached);
    dk::UniqueMemBlock texMem = makeMem(dev, 0x10000, DkMemBlockFlags_GpuCached | DkMemBlockFlags_Image);
    dk::UniqueMemBlock cmdMem = makeMem(dev, 0x10000, DkMemBlockFlags_CpuUncached | DkMemBlockFlags_GpuCached);

    dk::Shader vsh, fsh;
    uint32_t codeOff = 0;
    if (!loadShader(vsh, codeMem, codeOff, "romfs:/vsh.dksh") ||
        !loadShader(fsh, codeMem, codeOff, "romfs:/fsh.dksh")) return 1;

    uint8_t *cpu = static_cast<uint8_t *>(data.getCpuAddr());
    const DkGpuAddr gpu = data.getGpuAddr();
    constexpr uint32_t UBO = 0x000, VBO = 0x100, IMGDESC = 0x200, SMPDESC = 0x300, STAGING = 0x400;

    // Bloque VSParams (std140): projMat, texSizeInv, translation.
    // En deko3d la y de clip apunta hacia arriba, por eso -2/H.
    const float params[20] = {
        2.0f / W, 0, 0, 0,
        0, -2.0f / H, 0, 0,
        0, 0, 1, 0,
        -1, 1, 0, 1,
        1.0f / 8, 1.0f / 8, 0, 0,
    };
    memcpy(cpu + UBO, params, sizeof(params));

    const Vertex quad[4] = {
        {440, 160, 0, 0}, {840, 160, 8, 0}, {440, 560, 0, 8}, {840, 560, 8, 8},
    };
    memcpy(cpu + VBO, quad, sizeof(quad));

    // Tablero 8x8 con la esquina superior izquierda en rojo (RGBA en bytes)
    uint32_t pixels[64];
    for (int y = 0; y < 8; y++)
        for (int x = 0; x < 8; x++)
            pixels[y * 8 + x] = ((x + y) & 1) ? 0xFF404040 : 0xFFFFFFFF;
    pixels[0] = pixels[1] = pixels[8] = pixels[9] = 0xFF0000FF;
    memcpy(cpu + STAGING, pixels, sizeof(pixels));

    dk::ImageLayout texLayout;
    dk::ImageLayoutMaker{dev}.setFormat(DkImageFormat_RGBA8_Unorm).setDimensions(8, 8).initialize(texLayout);
    dk::Image tex;
    tex.initialize(texLayout, texMem, 0);
    dk::ImageView texView{tex};

    reinterpret_cast<dk::ImageDescriptor *>(cpu + IMGDESC)->initialize(texView);
    dk::Sampler sampler;
    sampler.setFilter(DkFilter_Nearest, DkFilter_Nearest);
    reinterpret_cast<dk::SamplerDescriptor *>(cpu + SMPDESC)->initialize(sampler);

    dk::UniqueQueue queue = dk::QueueMaker{dev}.setFlags(DkQueueFlags_Graphics).create();
    dk::UniqueCmdBuf cmd = dk::CmdBufMaker{dev}.create();
    cmd.addMemory(cmdMem, 0, cmdMem.getSize());

    cmd.copyBufferToImage(DkCopyBuf{gpu + STAGING, 0, 0}, texView, DkImageRect{0, 0, 0, 8, 8, 1});
    queue.submitCommands(cmd.finishList());
    queue.waitIdle();

    const std::array<DkVtxAttribState, 2> attribs = {
        DkVtxAttribState{0, 0, offsetof(Vertex, x), DkVtxAttribSize_2x32, DkVtxAttribType_Float, 0},
        DkVtxAttribState{0, 0, offsetof(Vertex, u), DkVtxAttribSize_2x32, DkVtxAttribType_Float, 0},
    };
    const std::array<DkVtxBufferState, 1> buffers = {DkVtxBufferState{sizeof(Vertex), 0}};

    DkCmdList lists[2];
    for (int i = 0; i < 2; i++) {
        dk::ImageView target{fb[i]};
        cmd.bindRenderTargets(&target);
        cmd.setViewports(0, DkViewport{0.0f, 0.0f, (float)W, (float)H, 0.0f, 1.0f});
        cmd.setScissors(0, DkScissor{0, 0, W, H});
        cmd.clearColor(0, DkColorMask_RGBA, 0.1f, 0.2f, 0.4f, 1.0f);
        cmd.bindShaders(DkStageFlag_GraphicsMask, {&vsh, &fsh});
        cmd.bindRasterizerState(dk::RasterizerState{}.setCullMode(DkFace_None));
        cmd.bindDepthStencilState(dk::DepthStencilState{}.setDepthTestEnable(false));
        cmd.bindColorState(dk::ColorState{});
        cmd.bindColorWriteState(dk::ColorWriteState{});
        cmd.bindUniformBuffer(DkStage_Vertex, 0, gpu + UBO, 0x100);
        cmd.bindImageDescriptorSet(gpu + IMGDESC, 1);
        cmd.bindSamplerDescriptorSet(gpu + SMPDESC, 1);
        cmd.bindTextures(DkStage_Fragment, 0, dkMakeTextureHandle(0, 0));
        cmd.bindVtxBuffer(0, gpu + VBO, sizeof(quad));
        cmd.bindVtxAttribState(attribs);
        cmd.bindVtxBufferState(buffers);
        cmd.draw(DkPrimitive_TriangleStrip, 4, 1, 0, 0);
        lists[i] = cmd.finishList();
    }

    dk::UniqueSwapchain swapchain = dk::SwapchainMaker{dev, nwindowGetDefault(), images}.create();

    padConfigureInput(1, HidNpadStyleSet_NpadStandard);
    PadState pad;
    padInitializeDefault(&pad);

    while (appletMainLoop()) {
        padUpdate(&pad);
        if (padGetButtonsDown(&pad) & HidNpadButton_Plus) break;
        const int slot = queue.acquireImage(swapchain);
        queue.submitCommands(lists[slot]);
        queue.presentImage(swapchain, slot);
    }

    queue.waitIdle();
    romfsExit();
    return 0;
}
