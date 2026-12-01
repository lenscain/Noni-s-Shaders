#version 120
/* Noni's Shaders - gbuffers_water */

#include "/lib/settings.glsl"
#include "/lib/util.glsl"
#include "/lib/waving.glsl"
#include "/lib/lighting.glsl"

uniform sampler2D gtexture;
uniform sampler2D shadowtex0;

uniform mat4 gbufferModelViewInverse;
uniform mat4 shadowModelView;
uniform mat4 shadowProjection;
uniform vec3 cameraPosition;
uniform vec3 sunPosition;
uniform vec3 shadowLightPosition;
uniform float rainStrength;
uniform float frameTimeCounter;
uniform float far;

varying vec2 texcoord;
varying vec2 lmcoord;
varying vec4 vColor;
varying vec3 normalW;
varying vec3 feetPlayerPos;
varying float isWater;

/* DRAWBUFFERS:0 */
void main() {
    vec4 tex = texture2D(gtexture, texcoord) * vColor;
    if (tex.a < 0.02) discard;

    vec3 albedo = tex.rgb;
    vec3 N = normalize(normalW);

    vec3 sunDirWorld     = normalize(mat3(gbufferModelViewInverse) * sunPosition);
    vec3 shadowLightDirW = normalize(mat3(gbufferModelViewInverse) * shadowLightPosition);
    float dither = ign(gl_FragCoord.xy);

    float alpha = tex.a;

#ifdef WATER_NORMALS
    if (isWater > 0.5) {
        vec2 worldXZ = feetPlayerPos.xz + cameraPosition.xz;
        vec3 wn = waterWaveNormal(worldXZ, frameTimeCounter);
        // Tilt the (mostly up-facing) water normal by the wave gradient.
        N = normalize(N + vec3(wn.x, 0.0, wn.z) * step(0.5, abs(N.y)));
    }
#endif

    float shadow = getSoftShadow(shadowtex0, feetPlayerPos, N, shadowLightDirW,
                                 shadowModelView, shadowProjection, dither);
    vec3 color = shadeSurface(albedo, N, lmcoord, shadow, 1.0,
                              sunDirWorld, shadowLightDirW, rainStrength);

    if (isWater > 0.5) {
        alpha = WATER_OPACITY;
        vec3 viewDirW = normalize(feetPlayerPos);          // camera -> fragment
        float f = 1.0 - saturate(dot(-viewDirW, N));
        float fresnel = f*f; fresnel *= fresnel*f;

#ifdef WATER_FRESNEL
        vec3 reflDir = reflect(viewDirW, N);
        vec3 skyRefl = getSkyColor(reflDir, sunDirWorld, rainStrength);
        color = mix(color, skyRefl, fresnel * 0.6);
        alpha = mix(alpha, 1.0, fresnel * 0.5);
#endif
        // Sharp sun/moon glint.
        vec3 H = normalize(shadowLightDirW - viewDirW);
        float spec = pow(saturate(dot(N, H)), 128.0) * shadow;
        color += getDirectLightColor(sunDirWorld) * spec * 2.0;
    }

    color = applyFog(color, feetPlayerPos, far, sunDirWorld, rainStrength);
    gl_FragData[0] = vec4(color, alpha);
}
