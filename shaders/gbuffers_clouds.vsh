#version 120
/* Noni's Shaders - gbuffers_clouds: vanilla clouds, sky-tinted + fogged */

varying vec2 texcoord;
varying vec4 vColor;
varying vec3 feetPlayerPos;

uniform mat4 gbufferModelViewInverse;

void main() {
    gl_Position = ftransform();
    vec4 viewPos = gl_ModelViewMatrix * gl_Vertex;
    feetPlayerPos = (gbufferModelViewInverse * viewPos).xyz;
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    vColor = gl_Color;
}
