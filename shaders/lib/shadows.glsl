/*
    Noni's Shaders - shadows.glsl
    Shadow map distortion + soft PCF sampling. Samplers and matrices are
    passed in as arguments to keep this include stage-agnostic.
*/

#ifndef SHADOWS_GLSL
#define SHADOWS_GLSL

#include "/lib/settings.glsl"
#include "/lib/util.glsl"

// Distort orthographic shadow clip coords so the area near the player
// gets more texels (sharper near shadows). Edges remain undistorted.
vec3 distortShadowClip(vec3 clipPos) {
    float len = length(clipPos.xy);
    float factor = (1.0 - SHADOW_DISTORTION) + SHADOW_DISTORTION * len;
    return vec3(clipPos.xy / factor, clipPos.z * 0.5);
}

// feetPlayerPos: position relative to the camera (gbufferModelViewInverse space).
vec3 worldToShadowScreen(vec3 feetPlayerPos, mat4 shadowModelView, mat4 shadowProjection) {
    vec3 shadowClip = (shadowProjection * (shadowModelView * vec4(feetPlayerPos, 1.0))).xyz;
    shadowClip = distortShadowClip(shadowClip);
    return shadowClip * 0.5 + 0.5;
}

// Golden-angle Vogel disk for evenly spread PCF taps.
vec2 vogelDisk(int i, int count, float phi) {
    float r = sqrt((float(i) + 0.5) / float(count));
    float theta = float(i) * 2.39996323 + phi;
    return r * vec2(cos(theta), sin(theta));
}

// Returns 1.0 fully lit, 0.0 fully shadowed.
float sampleShadow(sampler2D shadowDepth, vec3 shadowScreenPos, float bias, float dither) {
    if (clamp(shadowScreenPos.xy, 0.0, 1.0) != shadowScreenPos.xy) return 1.0;

#if SHADOW_SOFTNESS == 0
    float d = texture2D(shadowDepth, shadowScreenPos.xy).r;
    return step(shadowScreenPos.z - bias, d);
#else
    float texel  = 1.0 / float(SHADOW_RESOLUTION);
    float radius = float(SHADOW_SOFTNESS) * 1.6;
    float phi    = dither * 6.28318530718;
    float sum    = 0.0;
    for (int i = 0; i < PCF_SAMPLES; i++) {
        vec2 off = vogelDisk(i, PCF_SAMPLES, phi) * radius * texel;
        float d = texture2D(shadowDepth, shadowScreenPos.xy + off).r;
        sum += step(shadowScreenPos.z - bias, d);
    }
    return sum / float(PCF_SAMPLES);
#endif
}

// High level helper: world-space shadow with normal-offset bias and a
// fade to fully-lit beyond SHADOW_DISTANCE. Returns 1.0 if SHADOWS is off.
float getSoftShadow(sampler2D shadowDepth, vec3 feetPlayerPos, vec3 normalW,
                    vec3 shadowLightDirW, mat4 shadowModelView, mat4 shadowProjection,
                    float dither) {
#ifdef SHADOWS
    float NdotL = dot(normalW, shadowLightDirW);
    if (NdotL <= 0.0) return 0.0; // self-shadowed back face

    float dist = sqrt(dot(feetPlayerPos,feetPlayerPos));
    float fade = 1.0 - smoothstep(SHADOW_DISTANCE * 0.8, SHADOW_DISTANCE, dist);
    if (fade <= 0.0) return 1.0;

    vec3 offsetPos = feetPlayerPos + normalW * 0.06;
    vec3 sp = worldToShadowScreen(offsetPos, shadowModelView, shadowProjection);
    float bias = SHADOW_BIAS * (1.0 + (1.0 - NdotL) * 2.0);
    float s = sampleShadow(shadowDepth, sp, bias, dither);
    return mix(1.0, s, fade);
#else
    return 1.0;
#endif
}

#endif // SHADOWS_GLSL
