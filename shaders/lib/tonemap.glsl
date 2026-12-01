/*
    Noni's Shaders - tonemap.glsl
    HDR tonemapping operators + film-style color grading.
*/

#ifndef TONEMAP_GLSL
#define TONEMAP_GLSL

#include "/lib/settings.glsl"
#include "/lib/util.glsl"

// Krzysztof Narkowicz's ACES filmic approximation.
vec3 tonemapACES(vec3 x) {
    const float a = 2.51, b = 0.03, c = 2.43, d = 0.59, e = 0.14;
    return saturate((x * (a * x + b)) / (x * (c * x + d) + e));
}

// Timothy Lottes operator (gentle highlight roll-off).
vec3 tonemapLottes(vec3 x) {
    const float a = 1.6, d = 0.977, hdrMax = 8.0, midIn = 0.18, midOut = 0.267;
    float b = (-pow(midIn, a) + pow(hdrMax, a) * midOut) /
              ((pow(hdrMax, a * d) - pow(midIn, a * d)) * midOut);
    float c = (pow(hdrMax, a * d) * pow(midIn, a) - pow(hdrMax, a) * pow(midIn, a * d) * midOut) /
              ((pow(hdrMax, a * d) - pow(midIn, a * d)) * midOut);
    return pow(x, vec3(a)) / (pow(x, vec3(a * d)) * b + c);
}

vec3 tonemapReinhard(vec3 x) {
    return x / (1.0 + x);
}

vec3 applyTonemap(vec3 c) {
#if TONEMAP == 1
    return tonemapACES(c);
#elif TONEMAP == 2
    return tonemapLottes(c);
#else
    return tonemapReinhard(c);
#endif
}

vec3 applyContrast(vec3 c, float k) {
    return (c - 0.5) * k + 0.5;
}

vec3 applySaturation(vec3 c, float s) {
    return mix(vec3(luma(c)), c, s);
}

vec3 applyVibrance(vec3 c, float v) {
    float l = luma(c);
    float sat = saturate(length(c - vec3(l)));
    return mix(vec3(l), c, 1.0 + v * (1.0 - sat));
}

vec3 applyWhiteBalance(vec3 c, float wb) {
    vec3 warm = vec3(1.06, 1.00, 0.90);
    vec3 cool = vec3(0.90, 1.00, 1.08);
    vec3 tint = wb >= 0.0 ? mix(vec3(1.0), warm, wb) : mix(vec3(1.0), cool, -wb);
    return c * tint;
}

float vignetteFactor(vec2 uv, float strength) {
    float d = length(uv - 0.5) * 1.41421356;
    return saturate(1.0 - strength * d * d);
}

vec3 applyDither(vec3 c, vec2 pixel) {
    float d = ign(pixel) - 0.5;
    return c + d / 255.0;
}

#endif // TONEMAP_GLSL
