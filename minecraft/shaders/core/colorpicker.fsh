#version 150

in vec2 FragCoord;
in vec2 Resolution;

uniform vec2 Size;
uniform int PickerType;
uniform float Hue;
uniform float Saturation;
uniform float Brightness;
uniform float Alpha;
uniform float CornerRadius;

out vec4 OutColor;

vec3 hsvToRgb(vec3 hsv) {
    vec3 col = vec3(hsv.x, hsv.x + 2.0/3.0, hsv.x + 4.0/3.0);
    col = clamp(abs(mod(col*2.0, 2.0)-1.0)*3.0 - 1.0, 0.0, 1.0)*hsv.z*hsv.y + hsv.z - hsv.z*hsv.y;
    return col;
}

float sdRoundRect(in vec2 p, in vec2 b, in float r) {
    vec2 q = abs(p) - b + r;
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

void main() {
    vec2 uv = FragCoord / Size;

    // Вычисляем SDF для закругленных углов
    vec2 center = Size / 2.0;
    vec2 hsize = Size / 2.0;
    float dist = sdRoundRect(FragCoord - center, hsize, CornerRadius);

    // Применяем сглаживание на краях
    float edgeSoftness = 1.0;
    float mask = 1.0 - smoothstep(-edgeSoftness, edgeSoftness, dist);

    vec3 color;
    float finalAlpha = Alpha * mask;

    if (PickerType == 0) {
        // SV Square
        float s = uv.x;
        float v = 1.0 - uv.y;
        color = hsvToRgb(vec3(Hue, s, v));

    } else if (PickerType == 1) {
        // Hue Bar - горизонтальный
        float h = uv.x; // Изменено с uv.y на uv.x для горизонтального направления
        color = hsvToRgb(vec3(h, 1.0, 1.0));

    } else if (PickerType == 2) {
        // Alpha Bar - яркий цвет слева, прозрачный справа
        vec3 baseColor = hsvToRgb(vec3(Hue, Saturation, Brightness));
        float alphaValue = 1.0 - uv.x; // Инвертируем: слева 1.0, справа 0.0
        color = baseColor;
        finalAlpha = alphaValue * Alpha * mask;
    }

    OutColor = vec4(color, finalAlpha);
}
