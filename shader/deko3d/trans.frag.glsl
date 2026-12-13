#version 460
layout(binding = 0) uniform sampler2D currentScene;
layout(binding = 1) uniform sampler2D frozenScene;
layout(binding = 2) uniform sampler2D transMap;
layout(std140, binding = 0) uniform FSParams {
    float prog;
    float vague;
};
layout(location = 0) out vec4 o_color;
/* Fragment shader dealing with transitions */

/* Normalized */
/* Vague [0, 512] normalized */

layout(location = 0) in vec2 v_texCoord;

void main()
{
    float transV = texture(transMap, v_texCoord).r;
    float cTransV = clamp(transV, prog, prog+vague);
    float alpha = (cTransV - prog) / vague;
    
    vec4 newFrag = texture(currentScene, v_texCoord);
    vec4 oldFrag = texture(frozenScene, v_texCoord);
    
    o_color = mix(newFrag, oldFrag, alpha);
}
