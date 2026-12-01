#version 120
/* Noni's Shaders - gbuffers_textured_lit: lit geometry fallback
   (also used by entities, hand, weather, beacon via Iris fallback chain) */

#include "/lib/settings.glsl"
#include "/lib/util.glsl"

varying vec2 texcoord;
varying vec2 lmcoord;
varying vec4 vColor;
varying vec3 normalW;
varying vec3 feetPlayerPos;

uniform mat4 gbufferModelViewInverse;

void main() {
    vec4 viewPos = gl_ModelViewMatrix * gl_Vertex;
    feetPlayerPos = (gbufferModelViewInverse * viewPos).xyz;

    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmcoord  = fixLightmap((gl_TextureMatrix[1] * gl_MultiTexCoord1).xy);
    vColor   = gl_Color;
    normalW  = normalize(mat3(gbufferModelViewInverse) * (gl_NormalMatrix * gl_Normal));

    gl_Position = gl_ProjectionMatrix * viewPos;
}
