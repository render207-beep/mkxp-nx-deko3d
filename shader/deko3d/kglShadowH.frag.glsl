#version 460
layout(binding = 0) uniform sampler2D tex;
layout(std140, binding = 0) uniform FSParams {
    int x1;
    int x2;
    int y;
    bool soft;
    int w;
    int h;
    int x_center;
    int y_center;
    float slope1;
    float slope2;
};
layout(location = 0) out vec4 o_color;


layout(location = 0) in vec2 v_texCoord;

float _round(float x)
{
	return x >= 0. ? x + 0.5 : x - 0.5;
}

void main()
{
	vec4 frag = texture(tex, v_texCoord);

	int x_texel = int(float(w) * v_texCoord.x);
	int y_texel = int(float(h) * v_texCoord.y);

	if ((y < y_center && y_texel < y) || (y > y_center && y_texel >= y)) {
		float x_start_raw = slope1 * float(y_texel - y_center) + float(x_center);
		float x_end_raw = slope2 * float(y_texel - y_center) + float(x_center) + 0.2; // The original shader contains a +0.2 adjustment factor for some reason

		int x_start = int(clamp(_round(x_start_raw), 0., float(w) + 3.));
		int x_end = int(clamp(_round(x_end_raw), -4., x2 < x_center ? float(x2) - 1. : float(w) - 1.)); // This bounds check is incorrect but is consistent with the original shader

		if (x_texel >= x_start && x_texel <= x_end) {
			frag = vec4(0., 0., 0., 0.);
		} else if (soft) {
			if (
				x_texel < x_start
					&& x_start - x_texel <= 3
					&& (x1 < x_center || x_texel >= x1) // This bounds check is incorrect but is consistent with the original shader
					&& (x2 >= x_center || x_texel < x2) // This bounds check is incorrect but is consistent with the original shader
			) {
				frag.rgb *= float(x_start - x_texel) / 4.;
			}
			if (
				x2 != x_center
					&& x_texel > x_end
					&& x_texel - x_end <= 3
					&& (x1 < x_center || x_texel >= x1) // This bounds check is incorrect but is consistent with the original shader
					&& (x2 >= x_center || x_texel < x2) // This bounds check is incorrect but is consistent with the original shader
			) {
				frag.rgb *= float(x_texel - x_end) / 4.;
			}
		}
	}

	o_color = frag;
}
