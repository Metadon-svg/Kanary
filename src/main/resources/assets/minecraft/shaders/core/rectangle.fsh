#version 150

float rdist(vec2 pos, vec2 size, vec4 radius) {
    radius.xy = (pos.x > 0.0) ? radius.xy : radius.wz;
    radius.x  = (pos.y > 0.0) ? radius.x : radius.y;

    vec2 v = abs(pos) - size + radius.x;
    return min(max(v.x, v.y), 0.0) + length(max(v, 0.0)) - radius.x;
}

float ralpha(vec2 size, vec2 coord, vec4 radius, float smoothness) {
    vec2 center = size * 0.5;
    float dist = rdist(center - (coord * size), center - 1.0, radius);
    return 1.0 - smoothstep(1.0 - smoothness, 1.0, dist);
}

const vec2[4] RECT_VERTICES_COORDS = vec2[] (
    vec2(0.0, 0.0),
    vec2(0.0, 1.0),
    vec2(1.0, 1.0),
    vec2(1.0, 0.0)
);

vec2 rvertexcoord(int id) {
    return RECT_VERTICES_COORDS[id % 4];
}

in vec2 FragCoord;
in vec2 Resolution;

uniform vec2 Size;
uniform float CornerRadius;
uniform float BlurRadius;
uniform float ShadowOffset;
uniform float ShadowStrength;
uniform float BorderThickness;
uniform float BorderSoftness;
uniform float EdgeSoftness;
uniform float DitherStrength;
uniform float Margin;
uniform float NoiseStrength;

uniform vec4 GradientColor1;
uniform vec4 GradientColor2;
uniform vec4 GradientColor3;
uniform vec4 GradientColor4;

uniform vec4 BorderColor1;
uniform vec4 BorderColor2;
uniform vec4 BorderColor3;
uniform vec4 BorderColor4;

uniform float GlobalAlpha;

uniform vec2 RadialCenter;
uniform vec2 RadialScale;
uniform float RadialRadius;

uniform int RingMode;
uniform float InnerRadius;
uniform float OuterRadius;
uniform int SegmentCount;
uniform float GapAngle;
uniform float RotationOffset;
uniform int HoverSegment;
uniform int PendingSegment;
uniform int FlashSegment;
uniform float FlashProgress;
uniform int IsFlashDelete;
uniform vec4 RingBaseColor;
uniform vec4 RingHoverColor;
uniform vec4 RingPendingColor;
uniform vec4 RingFlashAddColor;
uniform vec4 RingFlashDeleteColor;

out vec4 OutColor;

const float PI = 3.14159265359;
const float TWO_PI = 6.28318530718;

float sdRoundRect(in vec2 p, in vec2 b, in float r) {
    vec2 q = abs(p) - b + r;
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

float sigmoid(float t) {
    return 1.0 / (1.0 + exp(-t));
}

float bayer8x8(vec2 pos) {
    int x = int(mod(pos.x, 8.0));
    int y = int(mod(pos.y, 8.0));

    if (y == 0) {
        if (x == 0) return 0.0/64.0;
        if (x == 1) return 32.0/64.0;
        if (x == 2) return 8.0/64.0;
        if (x == 3) return 40.0/64.0;
        if (x == 4) return 2.0/64.0;
        if (x == 5) return 34.0/64.0;
        if (x == 6) return 10.0/64.0;
        if (x == 7) return 42.0/64.0;
    } else if (y == 1) {
        if (x == 0) return 48.0/64.0;
        if (x == 1) return 16.0/64.0;
        if (x == 2) return 56.0/64.0;
        if (x == 3) return 24.0/64.0;
        if (x == 4) return 50.0/64.0;
        if (x == 5) return 18.0/64.0;
        if (x == 6) return 58.0/64.0;
        if (x == 7) return 26.0/64.0;
    } else if (y == 2) {
        if (x == 0) return 12.0/64.0;
        if (x == 1) return 44.0/64.0;
        if (x == 2) return 4.0/64.0;
        if (x == 3) return 36.0/64.0;
        if (x == 4) return 14.0/64.0;
        if (x == 5) return 46.0/64.0;
        if (x == 6) return 6.0/64.0;
        if (x == 7) return 38.0/64.0;
    } else if (y == 3) {
        if (x == 0) return 60.0/64.0;
        if (x == 1) return 28.0/64.0;
        if (x == 2) return 52.0/64.0;
        if (x == 3) return 20.0/64.0;
        if (x == 4) return 62.0/64.0;
        if (x == 5) return 30.0/64.0;
        if (x == 6) return 54.0/64.0;
        if (x == 7) return 22.0/64.0;
    } else if (y == 4) {
        if (x == 0) return 3.0/64.0;
        if (x == 1) return 35.0/64.0;
        if (x == 2) return 11.0/64.0;
        if (x == 3) return 43.0/64.0;
        if (x == 4) return 1.0/64.0;
        if (x == 5) return 33.0/64.0;
        if (x == 6) return 9.0/64.0;
        if (x == 7) return 41.0/64.0;
    } else if (y == 5) {
        if (x == 0) return 51.0/64.0;
        if (x == 1) return 19.0/64.0;
        if (x == 2) return 59.0/64.0;
        if (x == 3) return 27.0/64.0;
        if (x == 4) return 49.0/64.0;
        if (x == 5) return 17.0/64.0;
        if (x == 6) return 57.0/64.0;
        if (x == 7) return 25.0/64.0;
    } else if (y == 6) {
        if (x == 0) return 15.0/64.0;
        if (x == 1) return 47.0/64.0;
        if (x == 2) return 7.0/64.0;
        if (x == 3) return 39.0/64.0;
        if (x == 4) return 13.0/64.0;
        if (x == 5) return 45.0/64.0;
        if (x == 6) return 5.0/64.0;
        if (x == 7) return 37.0/64.0;
    } else if (y == 7) {
        if (x == 0) return 63.0/64.0;
        if (x == 1) return 31.0/64.0;
        if (x == 2) return 55.0/64.0;
        if (x == 3) return 23.0/64.0;
        if (x == 4) return 61.0/64.0;
        if (x == 5) return 29.0/64.0;
        if (x == 6) return 53.0/64.0;
        if (x == 7) return 21.0/64.0;
    }
    return 0.0;
}

float random(vec2 st) {
    return fract(sin(dot(st.xy, vec2(12.9898, 78.233))) * 43758.5453123);
}

float sdRing(vec2 p, float innerR, float outerR) {
    float dist = length(p);
    float midR = (innerR + outerR) * 0.5;
    float thickness = (outerR - innerR) * 0.5;
    return abs(dist - midR) - thickness;
}

vec4 renderRing() {
    vec2 center = Resolution * 0.5;
    vec2 p = FragCoord - center;
    float dist = length(p);
    float angle = atan(p.y, p.x);

    float ringDist = sdRing(p, InnerRadius, OuterRadius);
    float ringAlpha = 1.0 - smoothstep(-EdgeSoftness, EdgeSoftness, ringDist);

    float segmentAngle = TWO_PI / float(SegmentCount);
    float normalizedAngle = mod(angle + PI * 0.5 - RotationOffset, TWO_PI);
    float withinSegment = mod(normalizedAngle, segmentAngle);
    float halfGap = GapAngle * 0.5;
    float gapStart = segmentAngle - halfGap;

    float gapFactor = 1.0;
    if (withinSegment < halfGap) {
        gapFactor = smoothstep(0.0, halfGap, withinSegment);
    } else if (withinSegment > gapStart) {
        gapFactor = smoothstep(segmentAngle, gapStart, withinSegment);
    }
    ringAlpha *= gapFactor;

    int segmentIndex = int(floor(normalizedAngle / TWO_PI * float(SegmentCount)));

    vec4 segmentColor = RingBaseColor;
    if (segmentIndex == PendingSegment) {
        segmentColor = RingPendingColor;
    } else if (segmentIndex == FlashSegment && FlashProgress > 0.0 && FlashProgress < 1.0) {
        vec4 flashColor = (IsFlashDelete == 1) ? RingFlashDeleteColor : RingFlashAddColor;
        float flashAlpha = 1.0 - FlashProgress;
        segmentColor = mix(RingBaseColor, flashColor, flashAlpha);
    } else if (segmentIndex == HoverSegment) {
        segmentColor = RingHoverColor;
    }

    float borderDist = abs(ringDist);
    float borderAlpha = 1.0 - smoothstep(BorderThickness, BorderThickness + BorderSoftness, borderDist);
    float borderGradient = (sin(angle) + 1.0) * 0.5;
    vec4 borderColor = mix(BorderColor1, BorderColor2, borderGradient);

    vec3 finalColor = segmentColor.rgb;
    float finalAlpha = ringAlpha * segmentColor.a * GlobalAlpha;

    finalColor = mix(finalColor, borderColor.rgb, borderAlpha * ringAlpha * borderColor.a);

    float noise = (random(FragCoord) - 0.5) * NoiseStrength * 0.02;
    finalColor += noise;

    return vec4(finalColor, finalAlpha);
}

void main() {
    if (RingMode == 1) {
        OutColor = renderRing();
        return;
    }

    vec2 uv = FragCoord / Resolution;

    vec2 centerPx = RadialCenter * Resolution;
    vec2 p = FragCoord - centerPx;

    float maxR = max(Resolution.x, Resolution.y);
    vec2 pRel = vec2(p.x / (RadialScale.x * maxR), p.y / (RadialScale.y * maxR));

    float dist = length(pRel);

    float radialGradient = clamp(dist / RadialRadius, 0.0, 1.0);

    const int ncolours = 4;
    float x = radialGradient * float(ncolours - 1);
    int n = int(x);
    float samplePlace = fract(x);

    vec4 gradientColor;
    if (n == 0) {
        gradientColor = mix(GradientColor1, GradientColor2, samplePlace);
    } else if (n == 1) {
        gradientColor = mix(GradientColor2, GradientColor3, samplePlace);
    } else if (n == 2) {
        gradientColor = mix(GradientColor3, GradientColor4, samplePlace);
    } else {
        gradientColor = GradientColor4;
    }

    float dither = (bayer8x8(FragCoord) - 0.5) * DitherStrength;
    gradientColor.rgb += dither;

    vec2 center = Resolution / 2.0;
    vec2 hsize = Resolution / 2.0 - vec2(Margin);

    float distShadow = clamp(sigmoid(sdRoundRect(FragCoord - center + vec2(0.0, ShadowOffset),
        hsize, CornerRadius + BlurRadius) / BlurRadius), 0.0, 1.0);

    float distRect = sdRoundRect(FragCoord - center, hsize, CornerRadius);

    vec3 shadowCol = vec3(0.0);

    float smoothedAlpha = 1.0 - smoothstep(-EdgeSoftness, EdgeSoftness, distRect);

    float borderDist = abs(distRect);
    float borderAlpha = 1.03 - smoothstep(BorderThickness, BorderThickness + BorderSoftness, borderDist);

    float borderGradientPos = FragCoord.y / Resolution.y;

    vec3 borderColor;
    float borderOpacity;

    if (borderGradientPos < 0.19) {
        float t = borderGradientPos / 0.19;
        borderColor = mix(BorderColor1.rgb, BorderColor2.rgb, t);
        borderOpacity = mix(BorderColor1.a, BorderColor2.a, t);
    } else if (borderGradientPos < 0.43) {
        float t = (borderGradientPos - 0.19) / (0.43 - 0.19);
        borderColor = mix(BorderColor2.rgb, BorderColor3.rgb, t);
        borderOpacity = mix(BorderColor2.a, BorderColor3.a, t);
    } else {
        float t = (borderGradientPos - 0.43) / (1.0 - 0.43);
        borderColor = mix(BorderColor3.rgb, BorderColor4.rgb, t);
        borderOpacity = mix(BorderColor3.a, BorderColor4.a, t);
    }

    vec3 finalCol = shadowCol;
    float finalAlpha = 0.0;

    if (distRect > 0.0) {
        finalAlpha = (1.0 - distShadow) * ShadowStrength * GlobalAlpha;
    }

    finalCol = mix(finalCol, gradientColor.rgb, smoothedAlpha);
    finalAlpha = max(finalAlpha, smoothedAlpha * GlobalAlpha);

    finalCol = mix(finalCol, borderColor, borderAlpha * smoothedAlpha * borderOpacity);

    float noise = (random(FragCoord + fract(sin(dot(FragCoord, vec2(12.9898, 78.233))) * 43758.5453)) - 0.5) * NoiseStrength;
    vec3 noiseColor = vec3(0.0);
    float noiseStrengthFinal = abs(noise) * 0.25;
    finalCol = mix(finalCol, noiseColor, noiseStrengthFinal * smoothedAlpha);

    OutColor = vec4(finalCol, finalAlpha);
}
