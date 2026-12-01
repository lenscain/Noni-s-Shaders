#version 120
/* Noni's Shaders - gbuffers_clouds */

#include "/lib/settings.glsl"
#include "/lib/util.glsl"
#include "/lib/sky.glsl"

uniform sampler2D gtexture;
uniform mat4 gbufferModelViewInverse;
uniform vec3 sunPosition;
uniform float rainStrength;
uniform float far;

varying vec2 texcoord;
varying vec4 vColor;
varying vec3 feetPlayerPos;

/* DRAWBUFFERS:0 */
void main() {
    vec4 color = texture2D(gtexture, texcoord) * vColor;
    if (color.a < 0.1) discard;

    vec3 sunDirWorld = normalize(mat3(gbufferModelViewInverse) * sunPosition);
    float dayF = getDayFactor(sunDirWorld);

    // Tint clouds with the time-of-day light so they sit in the scene.
    vec3 lit = color.rgb * mix(vec3(0.22, 0.26, 0.40), getSunlightColor(sunDirWorld) * 0.4 + 0.7, dayF);
    lit = applyFog(lit, feetPlayerPos, far, sunDirWorld, rainStrength);

    gl_FragData[0] = vec4(lit, color.a);
}
