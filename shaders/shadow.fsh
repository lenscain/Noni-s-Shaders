#version 120
/* Noni's Shaders - shadow pass fragment: discard transparent texels so they
   do not cast solid shadows. Depth is written automatically to shadowtex. */

uniform sampler2D gtexture;

varying vec2 texcoord;
varying vec4 vColor;

void main() {
    vec4 color = texture2D(gtexture, texcoord) * vColor;
    if (color.a < 0.1) discard;
    gl_FragData[0] = color;
}
