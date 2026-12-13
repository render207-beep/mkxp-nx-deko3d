#version 460
layout(std140, binding = 0) uniform VSParams {
    mat4 projMat;
};

layout(location = 0) in vec2 position;

void main()
{
	gl_Position = projMat * vec4(position, 0, 1);
}
