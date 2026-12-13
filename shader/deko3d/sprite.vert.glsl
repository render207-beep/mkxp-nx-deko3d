#version 460
layout(std140, binding = 0) uniform VSParams {
    mat4 projMat;
    mat4 spriteMat;
    vec2 texSizeInv;
    vec2 patternSizeInv;
    vec2 patternScroll;
    vec2 patternZoom;
    bool renderPattern;
    bool patternTile;
};




layout(location = 0) in vec2 position;
layout(location = 1) in vec2 texCoord;

layout(location = 0) out vec2 v_texCoord;
layout(location = 2) out vec2 v_patCoord;

void main()
{
	gl_Position = projMat * spriteMat * vec4(position, 0, 1);
    
    v_texCoord = texCoord * texSizeInv;
    
    if (renderPattern) {
        if (patternTile) {
            vec2 scroll = patternScroll * (patternSizeInv / texSizeInv);
            v_patCoord = (texCoord * (patternSizeInv / patternZoom)) - (scroll * patternSizeInv);
        }
        else {
            vec2 scroll = patternScroll * (patternSizeInv / texSizeInv);
            v_patCoord = (texCoord * (texSizeInv / patternZoom)) - (scroll * texSizeInv);
        }
    }
}
