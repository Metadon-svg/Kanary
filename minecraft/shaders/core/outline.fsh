#version 150

in vec2 FragCoord;
in vec2 Resolution;

uniform float CornerRadius;
uniform float BorderThickness;
uniform float BorderSoftness;
uniform float Margin;
uniform float GlobalAlpha;
uniform vec4 BorderColor;

out vec4 OutColor;

// Signed distance function для скругленного прямоугольника
float sdRoundRect(in vec2 p, in vec2 b, in float r) {
    vec2 q = abs(p) - b + r;
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

void main() {
    vec2 center = Resolution / 2.0;
    vec2 hsize = Resolution / 2.0 - vec2(Margin);

    // Основной прямоугольник
    float distRect = sdRoundRect(FragCoord - center, hsize, CornerRadius);

    // Обводка
    float borderDist = abs(distRect);
    float borderAlpha = 1.0 - smoothstep(BorderThickness, BorderThickness + BorderSoftness, borderDist);

    // Только обводка без заполнения
    vec3 finalCol = BorderColor.rgb;
    float finalAlpha = borderAlpha * BorderColor.a;

    OutColor = vec4(finalCol, finalAlpha * GlobalAlpha);
}
