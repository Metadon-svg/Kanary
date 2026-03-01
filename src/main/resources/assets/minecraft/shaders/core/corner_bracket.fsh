#version 150

in vec2 FragCoord;

uniform vec2 Size;
uniform float Radius;
uniform float Thickness;
uniform vec3 StrokeColor;
uniform float Alpha;

out vec4 OutColor;

float sdSegment(vec2 p, vec2 a, vec2 b) {
    vec2 pa = p - a, ba = b - a;
    float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
    return length(pa - ba * h);
}

float sdArc(vec2 p, vec2 center, float r) {
    vec2 d = p - center;

    if (d.x <= 0.0 && d.y >= 0.0) {
        return abs(length(d) - r);
    }

    vec2 ep1 = center + vec2(-r, 0.0);
    vec2 ep2 = center + vec2(0.0, r);
    return min(length(p - ep1), length(p - ep2));
}

void main() {
    vec2 p = FragCoord;

    float r = Radius;
    float cx = r + 0.5;
    float cy = Size.y - r - 0.5;

    float d1 = sdSegment(p, vec2(0.5, 0.0), vec2(0.5, cy));
    float d2 = sdArc(p, vec2(cx, cy), r);
    float d3 = sdSegment(p, vec2(cx, Size.y - 0.5), vec2(Size.x - 0.5, Size.y - 0.5));

    float dist = min(d1, min(d2, d3));

    float halfStroke = Thickness * 0.5;
    float a = 1.0 - smoothstep(halfStroke - 0.6, halfStroke + 0.6, dist);

    if (a < 0.01) discard;

    OutColor = vec4(StrokeColor, a * Alpha);
}
