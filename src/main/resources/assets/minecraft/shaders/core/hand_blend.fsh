#version 150

uniform sampler2D Sampler0;
uniform sampler2D Sampler1;
uniform sampler2D Sampler2;
uniform int BlendMode;
uniform float BlendIntensity;
uniform float Shader1Strength;
uniform float Shader2Strength;

in vec2 TexCoord;
out vec4 OutColor;

void main() {
    vec4 s1 = texture(Sampler0, TexCoord);
    vec4 s2 = texture(Sampler1, TexCoord);
    float depth = texture(Sampler2, TexCoord).r;

    if (depth >= 0.9999) {
        OutColor = vec4(s1.rgb, 1.0);
        return;
    }

    vec3 c1 = s1.rgb * Shader1Strength;
    vec3 c2 = s2.rgb * Shader2Strength;
    vec3 result;

    if (BlendMode == 0) {
        result = mix(c1, c2, 0.5);
    } else if (BlendMode == 1) {
        result = c1 + c2;
    } else if (BlendMode == 2) {
        result = c1 * c2;
    } else {
        result = abs(c1 - c2);
    }

    result = mix(s1.rgb, result, BlendIntensity);
    OutColor = vec4(clamp(result, 0.0, 1.0), 1.0);
}
