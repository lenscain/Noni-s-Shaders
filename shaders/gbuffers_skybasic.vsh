#version 120
/* Noni's Shaders - gbuffers_skybasic: procedural sky dome + horizon */

varying vec3 worldDir;

uniform mat4 gbufferModelViewInverse;

void main() {
    gl_Position = ftransform();
    vec3 viewPos = (gl_ModelViewMatrix * gl_Vertex).xyz;
    worldDir = mat3(gbufferModelViewInverse) * viewPos;
}
