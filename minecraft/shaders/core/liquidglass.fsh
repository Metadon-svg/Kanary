#version 150

in vec2 FragCoord;
in vec2 TexCoord;
in vec4 FragColor;

uniform sampler2D Sampler0;
uniform vec2 Size;
uniform vec2 Offset;
uniform vec4 Radius;
uniform float Smoothness;
uniform float CornerSmoothness;
uniform float GlobalAlpha;

uniform float FresnelPower;
uniform float DistortStrength;
uniform float BlurRadius;
uniform float Brightness;
uniform float ShadowOffset;
uniform float ShadowStrength;
uniform float ShadowBlurRadius;

out vec4 OutColor;

vec3 blurSample(sampler2D tex, vec2 uv) {
    vec2 texel = BlurRadius / vec2(textureSize(tex, 0));
    vec3 sum = texture(tex, uv).rgb;
    // 8 fixed directions (no cos/sin) x 3 rings = 24 + 1 center = 25 samples total
    const vec2 dirs[8] = vec2[8](
        vec2( 1.0,     0.0    ),
        vec2( 0.7071,  0.7071 ),
        vec2( 0.0,     1.0    ),
        vec2(-0.7071,  0.7071 ),
        vec2(-1.0,     0.0    ),
        vec2(-0.7071, -0.7071 ),
        vec2( 0.0,    -1.0    ),
        vec2( 0.7071, -0.7071 )
    );
    for (int d = 0; d < 8; d++) {
        sum += texture(tex, uv + dirs[d] * texel * 0.333).rgb;
        sum += texture(tex, uv + dirs[d] * texel * 0.667).rgb;
        sum += texture(tex, uv + dirs[d] * texel).rgb;
    }
    return sum / 25.0;
}

float sigmoid(float t) {
    return 1.0 / (1.0 + exp(-t));
}

float roundedBoxSDF(vec2 p, vec2 b, vec4 r, float smoothness) {
    r.xy = (p.x > 0.0) ? r.xy : r.zw;
    r.x = (p.y > 0.0) ? r.x : r.y;
    vec2 q = abs(p) - b + r.x;
    vec2 q_clamped = max(q, 0.0);
    float len = pow(pow(q_clamped.x, smoothness) + pow(q_clamped.y, smoothness), 1.0/smoothness);
    return min(max(q.x, q.y), 0.0) + len - r.x;
}

void main() {
    vec2 center = Size * 0.5;
    vec2 box_half_size = center - 1.0;
    // FragCoord is now in pixel space (with offset), map to shape-relative
    vec2 pos = FragCoord - center;

    float distance = roundedBoxSDF(-pos, box_half_size, Radius, CornerSmoothness);
    float alpha = 1.0 - smoothstep(1.0 - Smoothness, 1.0, distance);

    // Shadow
    float shadowAlpha = 0.0;
    if (ShadowStrength > 0.001) {
        float shadowDist = roundedBoxSDF(-pos + vec2(0.0, ShadowOffset), box_half_size, Radius, CornerSmoothness);
        float distShadow = clamp(sigmoid(shadowDist / max(ShadowBlurRadius, 0.01)), 0.0, 1.0);
        if (distance > 0.0) {
            shadowAlpha = (1.0 - distShadow) * ShadowStrength * GlobalAlpha;
        }
    }

    if (alpha < 0.001 && shadowAlpha < 0.001) {
        discard;
    }

    // If we're only in the shadow region
    if (alpha < 0.001) {
        OutColor = vec4(0.0, 0.0, 0.0, shadowAlpha);
        return;
    }

    float distToEdge = abs(roundedBoxSDF(pos, box_half_size, Radius, CornerSmoothness));

    // Edge gradient: 1.0 at edge, 0.0 at center
    float edgeWidth = min(box_half_size.x, box_half_size.y);
    float edge_gradient = 1.0 - clamp(distToEdge / edgeWidth, 0.0, 1.0);

    float fresnel;
    if (FresnelPower > 20.0) {
        fresnel = exp(FresnelPower * log(clamp(edge_gradient, 0.001, 1.0)));
    } else {
        fresnel = pow(clamp(edge_gradient, 0.001, 1.0), FresnelPower);
    }
    fresnel = clamp(fresnel, 0.0, 1.0);

    // Normalize pos to 0-1 range for distortion calculation
    vec2 normPos = FragCoord / Size;
    vec2 fromCenter = normPos - 0.5;

    // Map offset to TexCoord using derivatives
    float dfx = dFdx(normPos.x);
    float dfy = dFdy(normPos.y);
    vec2 texPerFragX = abs(dfx) > 0.0001 ? dFdx(TexCoord) / dfx : vec2(0.0);
    vec2 texPerFragY = abs(dfy) > 0.0001 ? dFdy(TexCoord) / dfy : vec2(0.0);

    vec2 texOffset = fromCenter.x * texPerFragX + fromCenter.y * texPerFragY;

    // Scale UV around rectangle center (magnification at edges)
    vec2 distortedTexCoord = TexCoord - texOffset * fresnel * DistortStrength;
    distortedTexCoord = clamp(distortedTexCoord, 0.002, 0.998);

    // Sample with blur
    vec3 blurred;
    if (BlurRadius > 0.1) {
        blurred = blurSample(Sampler0, distortedTexCoord);
    } else {
        blurred = texture(Sampler0, distortedTexCoord).rgb;
    }

    vec4 texColor = vec4(blurred, 1.0) * FragColor;

    // Apply brightness
    texColor.rgb *= Brightness;

    float finalAlpha = max(shadowAlpha, alpha * GlobalAlpha);
    vec3 finalColor = mix(vec3(0.0), texColor.rgb, alpha);

    OutColor = vec4(finalColor, finalAlpha);
}
