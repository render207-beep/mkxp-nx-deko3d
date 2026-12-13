#version 460
layout(binding = 0) uniform sampler2D tex;
layout(std140, binding = 0) uniform FSParams {
    int y1;
    int y2;
    int x;
    bool wall;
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

	if ((x < x_center && x_texel < x) || (x > x_center && x_texel >= x)) {
		float y_start_raw = slope1 * float(x_texel - x_center) + float(y_center);
		float y_end_raw = slope2 * float(x_texel - x_center) + float(y_center) + 0.2; // The original shader contains a +0.2 adjustment factor for some reason

		int y_start = wall && y1 >= y_center ? y1 : int(clamp(_round(y_start_raw), 0., float(h) + 3.));
		int y_end = wall && y2 >= y_center ? y2 - 1 : int(clamp(_round(y_end_raw), -4., y2 < y_center ? float(y2) - 1. : float(h) - 1.)); // This bounds check is incorrect but is consistent with the original shader

		if (y_texel >= y_start && y_texel <= y_end) {
			frag = vec4(0., 0., 0., 0.);
		} else if (soft) {
			if (
				(!wall || y1 < y_center)
					&& y_texel < y_start
					&& y_start - y_texel <= 3
					&& (y1 < y_center || y_texel >= y1) // This bounds check is incorrect but is consistent with the original shader
					&& (y2 >= y_center || y_texel < y2) // This bounds check is incorrect but is consistent with the original shader
			) {
				frag.rgb *= float(y_start - y_texel) / 4.;
			}
			if (
				y2 != y_center
					&& (!wall || y2 < y_center)
					&& y_texel > y_end
					&& y_texel - y_end <= 3
					&& (y1 < y_center || y_texel >= y1) // This bounds check is incorrect but is consistent with the original shader
					&& (y2 >= y_center || y_texel < y2) // This bounds check is incorrect but is consistent with the original shader
			) {
				frag.rgb *= float(y_texel - y_end) / 4.;
			}
		}
	}

	o_color = frag;
}
