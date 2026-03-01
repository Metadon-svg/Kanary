#version 150

in vec2 FragCoord;
in vec2 Resolution;

uniform vec2 Size;
uniform vec4 Color;
uniform int FadeEnabled;

out vec4 OutColor;

void main() {
    vec2 uv = FragCoord / Resolution;

    float alpha = Color.a;

    if (FadeEnabled == 1) {
        // Определяем, горизонтальная или вертикальная линия
        float t;
        if (Resolution.x > Resolution.y) {
            // Горизонтальная линия - градиент по X
            t = uv.x;
        } else {
            // Вертикальная линия - градиент по Y
            t = uv.y;
        }

        // Градиент: 0% в начале, 100% в центре, 0% в конце
        float fade;
        if (t < 0.5) {
            fade = t * 2.0;
        } else {
            fade = (1.0 - t) * 2.0;
        }

        alpha *= fade;
    }

    OutColor = vec4(Color.rgb, alpha);
}
