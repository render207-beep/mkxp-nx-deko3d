#version 460
layout(binding = 0) uniform sampler2D source;
layout(binding = 1) uniform sampler2D destination;
layout(std140, binding = 0) uniform FSParams {
    vec4 subRect;
    float opacity;
};
layout(location = 0) out vec4 o_color;
/* Shader for approximating the way RMXP does bitmap
 * blending via DirectDraw */




layout(location = 0) in vec2 v_texCoord;

void main()
{
	vec2 coor = v_texCoord;
	vec2 dstCoor = (coor - subRect.xy) * subRect.zw;

	vec4 srcFrag = texture(source, coor);
	vec4 dstFrag = texture(destination, dstCoor);

	vec4 resFrag;

	float co1 = srcFrag.a * opacity;
	float co2 = dstFrag.a * (1.0 - co1);
	resFrag.a = co1 + co2;

	if (resFrag.a == 0.0)
		resFrag.rgb = srcFrag.rgb;
	else
		resFrag.rgb = (co1*srcFrag.rgb + co2*dstFrag.rgb) / resFrag.a;

	o_color = resFrag;
}
