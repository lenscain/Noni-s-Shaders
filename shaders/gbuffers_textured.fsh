#version 120
/* Noni's Shaders - gbuffers_textured */

uniform sampler2D gtexture;

varying vec2 texcoord;
varying vec4 vColor;

/* DRAWBUFFERS:0 */
void main() {
    vec4 color = texture2D(gtexture, texcoord) * vColor;
    if (color.a < 0.1) discard;
    gl_FragData[0] = color;
}
