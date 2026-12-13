#version 460
layout(std140, binding = 0) uniform FSParams {
    vec4 color;
};
layout(location = 0) out vec4 o_color;


void main()
{
	o_color = color;
}
