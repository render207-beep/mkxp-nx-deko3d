#version 460
layout(binding = 0) uniform sampler2D tex;
layout(std140, binding = 0) uniform FSParams {
    float alpha;
};
layout(location = 0) out vec4 o_color;


layout(location = 0) in vec2 v_texCoord;

void main()
{
	o_color = texture(tex, v_texCoord);
	o_color.a *= alpha;
}
