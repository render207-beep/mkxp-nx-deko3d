#version 460
layout(binding = 0) uniform sampler2D source;
layout(binding = 1) uniform sampler2D destination;
layout(std140, binding = 0) uniform FSParams {
    vec4 subRect;
    float opacity;
};
layout(location = 0) out vec4 o_color;



layout(location = 0) in vec2 v_texCoord;

void main()
{
	vec2 coor = v_texCoord;
	vec2 dstCoor = (coor - subRect.xy) * subRect.zw;

	vec4 srcFrag = texture(source, coor);
	vec4 dstFrag = texture(destination, dstCoor);

	o_color = vec4(dstFrag.rgb - opacity * srcFrag.rgb, 1.);
}
