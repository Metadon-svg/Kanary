#version 150

in vec3 Position;
in vec4 Color;
in vec3 Normal;

uniform mat4 ModelViewMat;
uniform mat4 ProjMat;

out vec3 fragNormal;
out vec4 vertexColor;

void main() {
    mat3 normalMatrix = mat3(ModelViewMat);
    fragNormal = normalMatrix * Normal;

    gl_Position = ProjMat * ModelViewMat * vec4(Position, 1.0);
    vertexColor = Color;
}
