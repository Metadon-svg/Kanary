#version 150

in vec3 Position;
in vec4 Color;

uniform mat4 ModelViewMat;
uniform mat4 ProjMat;
uniform vec2 Size;
uniform vec2 Offset;

out vec2 FragCoord;
out vec2 Resolution;

const vec2[4] RECT_VERTICES_COORDS = vec2[](
    vec2(0.0, 0.0),
    vec2(0.0, 1.0),
    vec2(1.0, 1.0),
    vec2(1.0, 0.0)
);

void main() {
    vec2 vertexCoord = RECT_VERTICES_COORDS[gl_VertexID % 4];
    FragCoord = vertexCoord * (Size + Offset * 2.0) - Offset;
    Resolution = Size;
    gl_Position = ProjMat * ModelViewMat * vec4(Position, 1.0);
}
