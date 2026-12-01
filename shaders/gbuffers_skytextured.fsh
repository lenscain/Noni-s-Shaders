#version 120
/* Noni's Shaders - gbuffers_skytextured */

#include "/lib/settings.glsl"
#include "/lib/util.glsl"

uniform sampler2D gtexture;

varying vec2 texcoord;
varying vec4 vColor;

/* DRAWBUFFERS:0 */
void main() {
    vec4 color = texture2D(gtexture, texcoord) * vColor;
    if (color.a < 0.01) discard;
    // Mild boost so the sun/moon spill into bloom for a soft glow.
    color.rgb *= 1.0 + luma(color.rgb) * 1.2;
    gl_FragData[0] = color;
}
