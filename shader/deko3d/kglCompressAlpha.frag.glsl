#version 460
layout(binding = 0) uniform sampler2D tex;
layout(location = 0) out vec4 o_color;

layout(location = 0) in vec2 v_texCoord;

void main()
{
	vec4 frag = texture(tex, v_texCoord);
	o_color = vec4(frag.a * frag.rgb, 0.);
}
