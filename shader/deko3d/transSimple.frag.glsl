#version 460
layout(binding = 0) uniform sampler2D frozenScene;
layout(binding = 1) uniform sampler2D currentScene;
layout(std140, binding = 0) uniform FSParams {
    float prog;
};
layout(location = 0) out vec4 o_color;
/* Fragment shader that produces a simple
 * fade in / fade out type transition */


layout(location = 0) in vec2 v_texCoord;

void main()
{
    vec4 newPixel = texture(currentScene, v_texCoord);
    vec4 oldPixel = texture(frozenScene, v_texCoord);

    o_color = mix(oldPixel, newPixel, prog);
}
