#version 460
layout(binding = 0) uniform sampler2D tex;
layout(location = 0) out vec4 o_color;


layout(location = 0) in vec2 v_texCoord;
layout(location = 1) in vec4 v_color;

void main()
{
	o_color = texture(tex, v_texCoord);
	o_color.a *= v_color.a;
}
