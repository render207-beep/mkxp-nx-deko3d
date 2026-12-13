#version 460
layout(location = 0) out vec4 o_color;

layout(location = 1) in vec4 v_color;

void main()
{
	o_color = v_color;
}
