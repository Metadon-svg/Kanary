#version 150

uniform int PickerType;
uniform float Hue;
uniform float Saturation;
uniform float Brightness;
uniform float Alpha;
uniform float CornerRadius;

in vec2 FragCoord;
in vec4 FragColor;

out vec4 fragColor;

vec3 hsv2rgb(vec3 c) {
    vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
    vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
    return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}

void main() {
    vec2 uv = FragCoord;
    vec3 rgb;
    float a = Alpha;
    if (PickerType == 0) {
        float s = clamp(uv.x, 0.0, 1.0);
        float v = clamp(1.0 - uv.y, 0.0, 1.0);
        rgb = hsv2rgb(vec3(Hue, s, v));
    } else if (PickerType == 1) {
        float h = clamp(uv.x, 0.0, 1.0);
        rgb = hsv2rgb(vec3(h, 1.0, 1.0));
    } else {
        float alphaVal = clamp(uv.x, 0.0, 1.0);
        rgb = hsv2rgb(vec3(Hue, Saturation, Brightness));
        a = alphaVal * Alpha;
    }
    fragColor = vec4(rgb, a) * FragColor;
}
