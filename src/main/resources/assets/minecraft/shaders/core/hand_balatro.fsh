#version 150

uniform sampler2D Sampler0;
uniform sampler2D Sampler1;
uniform float Time;
uniform vec2 Resolution;
uniform vec3 BColor1;
uniform vec3 BColor2;
uniform vec3 BColor3;
uniform vec3 BColor4;

in vec2 TexCoord;
out vec4 OutColor;

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = hash(i);
    float b = hash(i + vec2(1.0, 0.0));
    float c = hash(i + vec2(0.0, 1.0));
    float d = hash(i + vec2(1.0, 1.0));
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
    float v = 0.0;
    float a = 0.5;
    vec2 shift = vec2(100.0);
    for (int i = 0; i < 5; i++) {
        v += a * noise(p);
        p = p * 2.0 + shift;
        a *= 0.5;
    }
    return v;
}

void main() {
    vec4 color = texture(Sampler0, TexCoord);
    float depth = texture(Sampler1, TexCoord).r;

    if (depth < 0.9999) {
        vec2 uv = TexCoord * Resolution / min(Resolution.x, Resolution.y);
        float t = Time * 0.5;

        float n1 = fbm(uv * 2.0 + vec2(t * 0.3, t * 0.2));
        float n2 = fbm(uv * 3.0 + vec2(t * -0.2, t * 0.4) + n1 * 2.0);
        float n3 = fbm(uv * 1.5 + vec2(t * 0.1, t * -0.3) + n2 * 1.5);

        vec3 c = BColor1;
        c = mix(c, BColor2, smoothstep(0.2, 0.5, n1));
        c = mix(c, BColor3, smoothstep(0.3, 0.6, n2));
        c = mix(c, BColor4, smoothstep(0.4, 0.7, n3));

        color.rgb = c;
    }

    OutColor = color;
}
