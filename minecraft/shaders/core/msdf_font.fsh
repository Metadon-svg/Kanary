#version 150

in vec2 TexCoord;
in vec4 FragColor;

uniform sampler2D Sampler0;
uniform float Range;
uniform float Thickness;
uniform float Smoothness;
uniform bool Outline;
uniform float OutlineThickness;
uniform vec4 OutlineColor;

uniform vec4 TextColor;
uniform bool UseGradient;
uniform vec4 GradientColor1;
uniform vec4 GradientColor2;
uniform vec2 GradientCenter;

out vec4 OutColor;

float median(vec3 color) {
    return max(min(color.r, color.g), min(max(color.r, color.g), color.b));
}

void main() {
    // FragColor.r = localX (0-1), FragColor.g = localY (0-1), FragColor.a = alpha
    vec2 localCoord = vec2(FragColor.r, FragColor.g);
    float inputAlpha = FragColor.a;

    // Sample distance field
    float dist = median(texture(Sampler0, TexCoord).rgb) - 0.5 + Thickness;
    vec2 h = vec2(dFdx(TexCoord.x), dFdy(TexCoord.y)) * textureSize(Sampler0, 0);
    float pixels = Range * inversesqrt(h.x * h.x + h.y * h.y);

    // Main text alpha
    float textAlpha = smoothstep(-Smoothness, Smoothness, dist * pixels);

    // Compute text color (with gradient if enabled)
    vec4 baseColor = TextColor;
    if (UseGradient) {
        vec2 delta = (localCoord - GradientCenter);
        float gradientDist = length(delta);
        float t = clamp(gradientDist, 0.0, 1.0);
        baseColor.rgb = mix(GradientColor1.rgb, GradientColor2.rgb, t);
    }

    // IMPORTANT:
    // - inputAlpha comes from vertex color alpha (used for per-vertex fade)
    // - TextColor.a / OutlineColor.a must behave like opacity/intensity
    // So we multiply them into the final alpha.
    float mainA = textAlpha * inputAlpha * baseColor.a;

    vec4 finalColor = vec4(baseColor.rgb, mainA);

    if (Outline) {
        float outlineAlpha = smoothstep(-Smoothness, Smoothness, (dist + OutlineThickness) * pixels);
        float outlineA = outlineAlpha * inputAlpha * OutlineColor.a;

        // Keep smooth RGB transition, but alpha is the maximum of outline/text.
        vec3 rgb = mix(OutlineColor.rgb, baseColor.rgb, textAlpha);
        float a = max(mainA, outlineA);
        finalColor = vec4(rgb, a);
    }

    OutColor = vec4(finalColor.rgb, clamp(finalColor.a, 0.0, 1.0));
}
