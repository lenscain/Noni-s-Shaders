#version 120
/* Noni's Shaders - gbuffers_textured: textured, unlit (particles, beams, glint) */

varying vec2 texcoord;
varying vec4 vColor;

void main() {
    gl_Position = ftransform();
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    vColor = gl_Color;
}
