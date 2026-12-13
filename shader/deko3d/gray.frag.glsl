#version 460
layout(binding = 0) uniform sampler2D tex;
layout(std140, binding = 0) uniform FSParams {
    float gray;
};
layout(location = 0) out vec4 o_color;


layout(location = 0) in vec2 v_texCoord;

const vec3 lumaF = vec3(.299, .587, .114);

void main()
{
	/* Sample source color */
	vec4 frag = texture(tex, v_texCoord);

	/* Apply gray */
	float luma = dot(frag.rgb, lumaF);
	frag.rgb = mix(frag.rgb, vec3(luma), gray);

	o_color = frag;
}
