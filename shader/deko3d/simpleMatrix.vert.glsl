#version 460
layout(std140, binding = 0) uniform VSParams {
    mat4 projMat;
    mat4 matrix;
    vec2 texSizeInv;
};



layout(location = 0) in vec2 position;
layout(location = 1) in vec2 texCoord;
layout(location = 2) in vec4 color;

layout(location = 0) out vec2 v_texCoord;
layout(location = 1) out vec4 v_color;

void main()
{
	gl_Position = projMat * matrix * vec4(position, 0, 1);

	v_texCoord = texCoord * texSizeInv;
	v_color = color;
}
