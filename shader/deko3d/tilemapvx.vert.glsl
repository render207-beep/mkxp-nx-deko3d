#version 460
layout(std140, binding = 0) uniform VSParams {
    mat4 projMat;
    vec2 texSizeInv;
    vec2 translation;
    vec2 aniOffset;
};




layout(location = 0) in vec2 position;
layout(location = 1) in vec2 texCoord;

layout(location = 0) out vec2 v_texCoord;

const vec2 atAreaA = vec2(9.0*32.0, 12.0*32.0);
const float atAreaCX = 12.0*32.0;
const float atAreaCW = 4.0*32.0;

void main()
{
	vec2 tex = texCoord;
	float pred;

	/* Type A autotiles shift horizontally */
	pred = float(tex.x <= atAreaA.x && tex.y <= atAreaA.y);
	tex.x += aniOffset.x * pred;

	/* Type C autotiles shift vertically */
	pred = float(tex.x >= atAreaCX && tex.x <= (atAreaCX+atAreaCW) && tex.y <= atAreaA.y);
	tex.y += aniOffset.y * pred;

	gl_Position = projMat * vec4(position + translation, 0, 1);

	v_texCoord = tex * texSizeInv;
}
