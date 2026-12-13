#version 460
layout(std140, binding = 0) uniform VSParams {
    mat4 projMat;
    vec2 texSizeInv;
};



layout(location = 0) in vec2 position;
layout(location = 1) in vec2 texCoord;

layout(location = 0) out vec2 v_texCoord;
layout(location = 3) out vec2 v_blurCoord[2];

void main()
{
	gl_Position = projMat * vec4(position, 0, 1);

	v_texCoord = texCoord * texSizeInv;
	v_blurCoord[0] = vec2(texCoord.x, texCoord.y-1.0) * texSizeInv;
	v_blurCoord[1] = vec2(texCoord.x, texCoord.y+1.0) * texSizeInv;
}
