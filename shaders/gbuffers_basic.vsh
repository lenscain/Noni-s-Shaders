#version 120
/* Noni's Shaders - gbuffers_basic: untextured colored geometry (lines, etc.) */

varying vec4 vColor;

void main() {
    gl_Position = ftransform();
    vColor = gl_Color;
}
