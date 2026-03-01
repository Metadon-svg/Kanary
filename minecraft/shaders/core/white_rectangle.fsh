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
 uniform float GlobalAlpha;

 uniform vec4 GradientColor1;
 uniform vec4 GradientColor2;
 uniform vec4 GradientColor3;
 uniform vec4 GradientColor4;

 uniform vec3 BorderColor;

 out vec4 OutColor;

 // Signed distance function Ð´Ð»Ñ ÑÐºÑ€ÑƒÐ³Ð»Ñ'Ð½Ð½Ð¾Ð³Ð¾ Ð¿Ñ€ÑÐ¼Ð¾ÑƒÐ³Ð¾Ð»ÑŒÐ½Ð¸ÐºÐ°
 float sdRoundRect(in vec2 p, in vec2 b, in float r) {
     vec2 q = abs(p) - b + r;
     return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
 }

 // Sigmoid Ñ„ÑƒÐ½ÐºÑ†Ð¸Ñ Ð´Ð»Ñ smooth step
 float sigmoid(float t) {
     return 1.0 / (1.0 + exp(-t));
 }

 // Bayer matrix 8x8 Ð´Ð»Ñ Ð´Ð¸Ð·ÐµÑ€Ð¸Ð½Ð³Ð°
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

 // Random noise function
 float random(vec2 st) {
     return fract(sin(dot(st.xy, vec2(12.9898, 78.233))) * 43758.5453123);
 }

 void main() {
     vec2 uv = FragCoord / Resolution;

     // Radial gradient from bottom-left to top-right
     float dx = FragCoord.x - 0.0;
     float dy = (Resolution.y - FragCoord.y) - 0.0;
     float maxDist = length(Resolution);
     float dist = length(vec2(dx, dy));
     float radialGradient = dist / maxDist;

     // Gradient interpolation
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

     // Ð"Ð¾Ð±Ð°Ð²Ð»ÑÐµÐ¼ Ð´Ð¸Ð·ÐµÑ€Ð¸Ð½Ð³ Ð´Ð»Ñ ÑƒÑÑ‚Ñ€Ð°Ð½ÐµÐ½Ð¸Ñ Ð±Ð°Ð½Ð´Ð¸Ð½Ð³Ð°
     float dither = (bayer8x8(FragCoord) - 0.5) * DitherStrength;
     gradientColor.rgb += dither;

     // ÐŸÐ°Ñ€Ð°Ð¼ÐµÑ‚Ñ€Ñ‹ Ñ‚ÐµÐ½Ð¸ Ð¸ ÑÐºÑ€ÑƒÐ³Ð»ÐµÐ½Ð¸Ñ
     vec2 center = Resolution / 2.0;
     vec2 hsize = Resolution / 2.0 - vec2(Margin);

     // Ð¢ÐµÐ½ÑŒ (ÑÐ¼ÐµÑ‰ÐµÐ½Ð° Ð²Ð½Ð¸Ð·)
     float distShadow = clamp(sigmoid(sdRoundRect(FragCoord - center + vec2(0.0, ShadowOffset),
         hsize, CornerRadius + BlurRadius) / BlurRadius), 0.0, 1.0);

     // ÐžÑÐ½Ð¾Ð²Ð½Ð¾Ð¹ Ð¿Ñ€ÑÐ¼Ð¾ÑƒÐ³Ð¾Ð»ÑŒÐ½Ð¸Ðº
     float distRect = sdRoundRect(FragCoord - center, hsize, CornerRadius);

     // Ð¡Ð³Ð»Ð°Ð¶Ð¸Ð²Ð°Ð½Ð¸Ðµ ÐºÑ€Ð°Ñ'Ð² Ð¿Ñ€ÑÐ¼Ð¾ÑƒÐ³Ð¾Ð»ÑŒÐ½Ð¸ÐºÐ°
     float smoothedAlpha = 1.0 - smoothstep(-EdgeSoftness, EdgeSoftness, distRect);

     // ÐžÐ±Ð²Ð¾Ð´ÐºÐ°
     float borderDist = abs(distRect);
     float borderAlpha = 1.03 - smoothstep(BorderThickness, BorderThickness + BorderSoftness, borderDist);

     vec3 finalCol = vec3(0.0);
     float finalAlpha = 0.0;

     if (distRect > 0.0) {
         finalAlpha = (1.0 - distShadow) * ShadowStrength;
     }

     finalCol = mix(finalCol, gradientColor.rgb, smoothedAlpha);
     finalAlpha = max(finalAlpha, smoothedAlpha);

     // Apply white border
     finalCol = mix(finalCol, BorderColor, borderAlpha * smoothedAlpha);

     // Add noise effect (black with 25% opacity)
     float noise = (random(FragCoord + fract(sin(dot(FragCoord, vec2(12.9898, 78.233))) * 43758.5453)) - 0.5) * NoiseStrength;
     vec3 noiseColor = vec3(0.0);
     float noiseStrengthFinal = abs(noise) * 0.25;
     finalCol = mix(finalCol, noiseColor, noiseStrengthFinal * smoothedAlpha);

     OutColor = vec4(finalCol, finalAlpha * GlobalAlpha);
 }
