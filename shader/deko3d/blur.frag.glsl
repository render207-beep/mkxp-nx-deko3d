#version 460
layout(binding = 0) uniform sampler2D tex;
layout(location = 0) out vec4 o_color;


layout(location = 0) in vec2 v_texCoord;
layout(location = 3) in vec2 v_blurCoord[2];

void main()
{
	vec4 frag = vec4(0, 0, 0, 0);

	frag += texture(tex, v_texCoord);
	frag += texture(tex, v_blurCoord[0]);
	frag += texture(tex, v_blurCoord[1]);

	o_color = frag / 3.0;
}
