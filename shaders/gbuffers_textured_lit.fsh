#version 120
/* Noni's Shaders - gbuffers_textured_lit */

#include "/lib/settings.glsl"
#include "/lib/util.glsl"
#include "/lib/lighting.glsl"

uniform sampler2D gtexture;
uniform sampler2D shadowtex0;

uniform mat4 gbufferModelViewInverse;
uniform mat4 shadowModelView;
uniform mat4 shadowProjection;
uniform vec3 sunPosition;
uniform vec3 shadowLightPosition;
uniform float rainStrength;
uniform float far;

varying vec2 texcoord;
varying vec2 lmcoord;
varying vec4 vColor;
varying vec3 normalW;
varying vec3 feetPlayerPos;

/* DRAWBUFFERS:0 */
void main() {
    vec4 tex = texture2D(gtexture, texcoord);
    if (tex.a < 0.1) discard;

    vec3 albedo = tex.rgb * vColor.rgb;
    vec3 sunDirWorld      = normalize(mat3(gbufferModelViewInverse) * sunPosition);
    vec3 shadowLightDirW  = normalize(mat3(gbufferModelViewInverse) * shadowLightPosition);
    float dither = ign(gl_FragCoord.xy);

    vec3 color = forwardShade(albedo, lmcoord, normalize(normalW), feetPlayerPos,
                              shadowtex0, shadowModelView, shadowProjection,
                              sunDirWorld, shadowLightDirW, rainStrength, far, dither);

    gl_FragData[0] = vec4(color, tex.a * vColor.a);
}
