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
in vec4 FragColor;

uniform vec2 Size;
uniform vec4 Radius;
uniform float Thickness;
uniform vec2 Smoothness;
uniform float Time;
uniform float AnimationSpeed;
uniform vec4 GradientColor0;
uniform vec4 GradientColor1;
uniform vec4 GradientColor2;

out vec4 OutColor;

vec3 getAnimatedGradient(vec2 pos, float time) {
    vec2 center = Size * 0.5;
    vec2 normalized = (pos - center) / max(center.x, center.y);

    float angle = atan(normalized.y, normalized.x);

    float rotatedAngle = angle + time * AnimationSpeed;

    float normalizedAngle = (rotatedAngle + 3.14159) / (2.0 * 3.14159);
    normalizedAngle = fract(normalizedAngle);

    vec3 color1 = GradientColor0.rgb;
    vec3 color2 = GradientColor1.rgb;
    vec3 color3 = GradientColor2.rgb;

    if (normalizedAngle < 0.33) {
        float t = normalizedAngle / 0.33;
        return mix(color1, color2, t);
    } else if (normalizedAngle < 0.66) {
        float t = (normalizedAngle - 0.33) / 0.33;
        return mix(color2, color3, t);
    } else {
        float t = (normalizedAngle - 0.66) / 0.34;
        return mix(color3, color1, t);
    }
}

void main() {
    vec2 center = Size * 0.5;
    vec2 currentPos = FragCoord.xy * Size;
    float dist = rdist(center - currentPos, center - 1.0, Radius);

    float alpha = smoothstep(1.0 - Thickness - Smoothness.x - Smoothness.y,
        1.0 - Thickness - Smoothness.y, dist);
    alpha *= 1.0 - smoothstep(1.0 - Smoothness.y, 1.0, dist);

    vec3 animatedColor = getAnimatedGradient(currentPos, Time);

    float borderMask = alpha;
    vec3 finalColor = mix(FragColor.rgb, animatedColor, borderMask * 0.8);

    vec4 color = vec4(finalColor, FragColor.a * alpha);

    if (color.a == 0.0) {
        discard;
    }

    OutColor = color;
}
