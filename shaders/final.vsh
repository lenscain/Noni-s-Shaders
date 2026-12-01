#version 120
/* Noni's Shaders - final vertex (fullscreen pass) */

varying vec2 texcoord;

void main() {
    gl_Position = ftransform();
    texcoord = gl_MultiTexCoord0.xy;
}
