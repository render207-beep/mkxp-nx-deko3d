#version 460
layout(std140, binding = 0) uniform FSParams {
    float alpha;
};
layout(location = 0) out vec4 o_color;


layout(location = 1) in vec4 v_color;

void main()
{
	o_color = vec4(v_color.rgb * alpha, 1);
}
