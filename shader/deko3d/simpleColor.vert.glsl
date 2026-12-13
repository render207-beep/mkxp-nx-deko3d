#version 460
layout(std140, binding = 0) uniform VSParams {
    mat4 projMat;
    vec2 texSizeInv;
    vec2 translation;
};



layout(location = 0) in vec2 position;
layout(location = 1) in vec2 texCoord;
layout(location = 2) in vec4 color;

layout(location = 0) out vec2 v_texCoord;
layout(location = 1) out vec4 v_color;

void main()
{
	gl_Position = projMat * vec4(position + translation, 0, 1);

	v_texCoord = texCoord * texSizeInv;
	v_color = color;
}
