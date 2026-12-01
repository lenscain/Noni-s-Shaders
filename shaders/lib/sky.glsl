/*
    Noni's Shaders - sky.glsl
    Cheap analytic sky + light color palette. All functions take the sun
    direction in world space (normalized) so the same palette drives the
    sky dome, fog and surface lighting for a coherent look.
*/

#ifndef SKY_GLSL
#define SKY_GLSL

#include "/lib/settings.glsl"
#include "/lib/util.glsl"

// Daylight amount in [0,1]: 0 deep night, 1 full day.
float getDayFactor(vec3 sunDirWorld) {
    return smoothstep(-0.08, 0.18, sunDirWorld.y);
}

// Twilight amount: peaks when the sun grazes the horizon.
float getDuskFactor(vec3 sunDirWorld) {
    return saturate(1.0 - abs(sunDirWorld.y) * 6.0);
}

// Direct sunlight color (warm at dawn/dusk, neutral at noon).
vec3 getSunlightColor(vec3 sunDirWorld) {
    float h = saturate(sunDirWorld.y);
    vec3 noon    = vec3(1.00, 0.96, 0.90);
    vec3 horizon = vec3(1.00, 0.48, 0.24);
    return mix(horizon, noon, smoothstep(0.0, 0.32, h));
}

// Moonlight: cool and dim.
vec3 getMoonlightColor() {
    return vec3(0.30, 0.40, 0.62);
}

// Ambient sky light color used to fill shadows.
vec3 getSkylightColor(vec3 sunDirWorld) {
    vec3 day   = vec3(0.50, 0.66, 0.95);
    vec3 dusk  = vec3(0.42, 0.32, 0.40);
    vec3 night = vec3(0.05, 0.08, 0.16);
    float d  = getDayFactor(sunDirWorld);
    float du = getDuskFactor(sunDirWorld);
    vec3 base = mix(night, day, d);
    return mix(base, dusk, du * 0.6);
}

// Full sky dome color for a given view direction (world space).
// rain in [0,1] desaturates and greys the sky.
vec3 getSkyColor(vec3 viewDirWorld, vec3 sunDirWorld, float rain) {
    float up = saturate(viewDirWorld.y);
    float d  = getDayFactor(sunDirWorld);
    float du = getDuskFactor(sunDirWorld);

    vec3 zenithDay   = vec3(0.16, 0.40, 0.90);
    vec3 horizonDay  = vec3(0.66, 0.80, 1.00);
    vec3 zenithNight = vec3(0.012, 0.020, 0.055);
    vec3 horizonNight= vec3(0.035, 0.050, 0.095);

    vec3 zenith  = mix(zenithNight, zenithDay, d);
    vec3 horizon = mix(horizonNight, horizonDay, d);

    // Warm band around the horizon during twilight.
    vec3 duskTint = vec3(1.0, 0.45, 0.22);
    horizon = mix(horizon, duskTint, du * 0.7);

    float grad = pow(1.0 - up, 2.2);
    vec3 sky = mix(zenith, horizon, grad);

    // Sun / moon glow.
    float sunDot = saturate(dot(viewDirWorld, sunDirWorld));
    float glow   = pow(sunDot, 8.0) * 0.6 + pow(sunDot, 256.0) * 4.0;
    sky += getSunlightColor(sunDirWorld) * glow * (d + du);

    // Rain: grey, flat sky.
    vec3 wet = vec3(0.34, 0.37, 0.40) * mix(0.25, 1.0, d);
    sky = mix(sky, wet, rain);

    // Artistic sky saturation control.
    sky = mix(vec3(luma(sky)), sky, SKY_SATURATION);

    return max(sky, 0.0);
}

// Distance fog that fades scene geometry toward the sky color near the
// render-distance edge. far = Minecraft 'far' uniform (render distance).
vec3 applyFog(vec3 color, vec3 feetPlayerPos, float far, vec3 sunDirWorld, float rain) {
#ifdef FOG
    float dist = sqrt(dot(feetPlayerPos,feetPlayerPos));
    float fogStart = far * 0.55;
    float fogEnd   = far * 0.92;
    float fogF = smoothstep(fogStart, fogEnd, dist) * FOG_DENSITY;
    fogF = saturate(fogF + rain * 0.30 * smoothstep(fogStart * 0.35, fogEnd, dist));
    vec3 viewDirW = feetPlayerPos / max(dist, 1e-4);
    vec3 fogCol = getSkyColor(viewDirW, sunDirWorld, rain);
    return mix(color, fogCol, fogF);
#else
    return color;
#endif
}

#endif // SKY_GLSL
