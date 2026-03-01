#version 150

uniform sampler2D Sampler0;
uniform sampler2D Sampler1;
uniform sampler2D Sampler2;
uniform float Time;
uniform vec2 Resolution;
uniform float BlurSize;
uniform float Quality;
uniform float Direction;
uniform float Refraction;
uniform float GlassBrightness;
uniform int EnableChromatic;
uniform int EnableDistortion;
uniform int HideHand;
uniform float BackgroundBlur;

in vec2 TexCoord;
out vec4 OutColor;

const float PI = 3.14159265359;
const float TAU = 6.28318530718;

vec3 blur(sampler2D tex, vec2 uv, float radius, float quality, float directions) {
    vec2 pixelSize = radius / Resolution;
    vec3 col = texture(tex, uv).rgb;
    float count = 1.0;

    for (float d = 0.0; d < TAU; d += TAU / directions) {
        for (float i = 1.0; i <= quality; i += 1.0) {
            vec2 offset = vec2(cos(d), sin(d)) * pixelSize * (i / quality);
            col += texture(tex, uv + offset).rgb;
            count += 1.0;
        }
    }

    return col / count;
}

void main() {
    vec4 color = texture(Sampler0, TexCoord);
    float depth = texture(Sampler1, TexCoord).r;
    bool isHand = depth < 0.9999;

    if (isHand) {
        if (HideHand == 1) {
            vec3 bg;
            if (BackgroundBlur <= 0.001) {
                bg = texture(Sampler2, TexCoord).rgb;
            } else {
                bg = blur(Sampler2, TexCoord, BackgroundBlur, Quality, Direction);
            }
            color.rgb = bg * GlassBrightness;
        } else {
            vec2 distortedUV = TexCoord;
            if (EnableDistortion == 1) {
                distortedUV += vec2(
                    sin(TexCoord.y * 20.0 + Time * 2.0) * 0.003 * Refraction,
                    cos(TexCoord.x * 20.0 + Time * 2.0) * 0.003 * Refraction
                );
            }

            if (EnableChromatic == 1) {
                float offset = Refraction * 0.002;
                float r = blur(Sampler0, distortedUV + vec2(offset, 0.0), BlurSize, Quality, Direction).r;
                float g = blur(Sampler0, distortedUV, BlurSize, Quality, Direction).g;
                float b = blur(Sampler0, distortedUV - vec2(offset, 0.0), BlurSize, Quality, Direction).b;
                color.rgb = vec3(r, g, b) * GlassBrightness;
            } else {
                color.rgb = blur(Sampler0, distortedUV, BlurSize, Quality, Direction) * GlassBrightness;
            }
        }
    }

    OutColor = color;
}
