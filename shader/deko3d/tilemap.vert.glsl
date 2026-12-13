#version 460
layout(std140, binding = 0) uniform VSParams {
    mat4 projMat;
    vec2 texSizeInv;
    vec2 translation;
    int aniIndex;
    int atFrames[7];
};



layout(location = 0) in vec2 position;
layout(location = 1) in vec2 texCoord;

layout(location = 0) out vec2 v_texCoord;

const int nAutotiles = 7;
const float tileW = 32.0;
const float tileH = 32.0;
const float autotileW = 3.0*tileW;
const float autotileH = 4.0*tileW;
const float atAreaW = autotileW;
const float atAreaH = autotileH*float(nAutotiles);
const float atAniOffsetX = 3.0*tileW;
const float atAniOffsetY = tileH;


void main()
{
    vec2 tex = texCoord;
    int atIndex = int(tex.y / autotileH);

    int pred = int(tex.x <= atAreaW && tex.y <= atAreaH);
    int frame = aniIndex - atFrames[atIndex] *
        int(floor((float(aniIndex) + 0.5) / float(atFrames[atIndex])));
    int row = frame / 8;
    int col = frame - 8 * row;
    tex.x += atAniOffsetX * float(col * pred);
    tex.y += atAniOffsetY * float(row * pred);

    gl_Position = projMat * vec4(position + translation, 0, 1);

    v_texCoord = tex * texSizeInv;
}
