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

in vec2 FragCoord; // normalized fragment coord relative to the primitive
                    in vec2 TexCoord;
                    in vec4 FragColor;

                    uniform sampler2D Sampler0;
                    uniform vec2 Size; // rectangle size
                    uniform vec4 Radius; // radius for each vertex
                    uniform float Smoothness; // edge smoothness
                    uniform float BlurRadius;

                    out vec4 OutColor;

                    const float DPI = 6.28318530718;
                    const float STEP = DPI / 16.0;

                    void main() {
                        vec2 multiplier = BlurRadius / textureSize(Sampler0, 0);

                        vec3 average = texture(Sampler0, TexCoord).rgb;
                        for (float d = 0.0; d < DPI; d += STEP) {
                            for (float i = 0.2; i <= 1.0; i += 0.2) {
                                average += texture(Sampler0, TexCoord + vec2(cos(d), sin(d)) * multiplier * i).rgb;
                            }
                        }
                        average /= 80.0;

                        vec4 color = vec4(average, 1.0) * FragColor;
                        color.a *= ralpha(Size, FragCoord, Radius, Smoothness);

                        if (color.a == 0.0) { // alpha test
                            discard;
                        }

                        OutColor = color;
                    }
