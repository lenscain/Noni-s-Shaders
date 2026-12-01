#version 120
/* Noni's Shaders - gbuffers_basic */

varying vec4 vColor;

/* DRAWBUFFERS:0 */
void main() {
    gl_FragData[0] = vColor;
}
