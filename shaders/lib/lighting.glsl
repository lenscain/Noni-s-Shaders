/*
    Noni's Shaders - lighting.glsl
    Unified surface shading: direct sun/moon (shadowed), sky ambient with a
    hemispheric term, warm block light, and a black-floor guard. Shared by
    the deferred opaque pass and the forward-lit translucent pass.
*/

#ifndef LIGHTING_GLSL
#define LIGHTING_GLSL

#include "/lib/settings.glsl"
#include "/lib/util.glsl"
#include "/lib/sky.glsl"
#include "/lib/shadows.glsl"

// Dominant light color, blended sun->moon by time of day.
vec3 getDirectLightColor(vec3 sunDirWorld) {
    float dayF = getDayFactor(sunDirWorld);
    vec3 sunCol  = getSunlightColor(sunDirWorld);
    vec3 moonCol = getMoonlightColor() * 0.16;
    return mix(moonCol, sunCol, dayF);
}

/*
    albedo            surface color (already tinted by vanilla biome/AO color)
    normalW           world-space normal
    lightmap          x = block light, y = sky light (both 0..1)
    shadow            0 shadowed .. 1 lit
    ao                extra ambient occlusion (1.0 = none)
    sunDirWorld       true sun direction (world space)
    shadowLightDirW   direction to the dominant light (sun by day / moon by night)
    rain              0..1 rain strength
*/
vec3 shadeSurface(vec3 albedo, vec3 normalW, vec2 lightmap, float shadow,
                  float ao, vec3 sunDirWorld, vec3 shadowLightDirW, float rain) {
    float dayF = getDayFactor(sunDirWorld);

    // --- Direct (sun/moon) ---
    float NdotL = saturate(dot(normalW, shadowLightDirW));
    vec3 directCol = getDirectLightColor(sunDirWorld);
    vec3 direct = directCol * NdotL * shadow * SUN_INTENSITY * (1.0 - rain * 0.7);

    // --- Sky ambient (hemispheric: brighter facing up) ---
    vec3 skyCol = getSkylightColor(sunDirWorld);
    float hemi = normalW.y * 0.5 + 0.5;
    float skyAccess = lightmap.y * lightmap.y;
    vec3 ambient = skyCol * SKY_AMBIENT * mix(0.55, 1.0, hemi) * skyAccess * ao;

    // --- Block light (warm, quadratic falloff) ---
    vec3 blockCol = mix(vec3(1.0), vec3(1.0, 0.52, 0.20), BLOCKLIGHT_TEMPERATURE);
    float bl = pow(lightmap.x, 2.2);
    vec3 block = blockCol * bl * BLOCKLIGHT_INTENSITY * mix(0.6, 1.0, ao);

    // --- Floor so caves never reach pure black ---
    vec3 minLight = vec3(MINIMUM_LIGHT) * (1.0 - skyAccess * dayF);

    return albedo * (ambient + block + direct + minLight);
}

// One-call forward shading for opaque lit gbuffers: shadow + surface + fog.
vec3 forwardShade(vec3 albedo, vec2 lmcoord, vec3 normalW, vec3 feetPlayerPos,
                  sampler2D shadowDepth, mat4 shadowModelView, mat4 shadowProjection,
                  vec3 sunDirWorld, vec3 shadowLightDirW, float rain, float far, float dither) {
    float shadow = getSoftShadow(shadowDepth, feetPlayerPos, normalW, shadowLightDirW,
                                 shadowModelView, shadowProjection, dither);
    vec3 color = shadeSurface(albedo, normalW, lmcoord, shadow, 1.0,
                              sunDirWorld, shadowLightDirW, rain);
    color = applyFog(color, feetPlayerPos, far, sunDirWorld, rain);
    return color;
}

#endif // LIGHTING_GLSL
