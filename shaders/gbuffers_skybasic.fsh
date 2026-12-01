#version 120
/* Noni's Shaders - gbuffers_skybasic */

#include "/lib/settings.glsl"
#include "/lib/util.glsl"
#include "/lib/sky.glsl"

uniform mat4 gbufferModelViewInverse;
uniform vec3 sunPosition;
uniform float rainStrength;

varying vec3 worldDir;

/* DRAWBUFFERS:0 */
void main() {
    vec3 sunDirWorld = normalize(mat3(gbufferModelViewInverse) * sunPosition);
    vec3 dir = normalize(worldDir);
    vec3 sky = getSkyColor(dir, sunDirWorld, rainStrength);
    gl_FragData[0] = vec4(sky, 1.0);
}
