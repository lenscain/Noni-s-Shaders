/*
    Noni's Shaders - waving.glsl
    Procedural vertex animation for foliage and water. Cheap sine stacks,
    anchored at the block base via topFactor so plants sway instead of slide.
*/

#ifndef WAVING_GLSL
#define WAVING_GLSL

#include "/lib/settings.glsl"
#include "/lib/util.glsl"

// topFactor in [0,1]: 0 at the rooted base, 1 at the free tip.
vec3 wavePlant(vec3 worldPos, float time, float topFactor) {
    float t = time * WAVING_SPEED;
    vec2 p = worldPos.xz * 0.65 + worldPos.y * 0.18;
    float w = sin(t * 1.3 + p.x + p.y) + 0.5 * sin(t * 2.1 + p.x * 1.7 - p.y * 1.3);
    vec3 off;
    off.x = w;
    off.z = cos(t * 1.05 + p.x * 1.3 + p.y);
    off.y = -abs(w) * 0.15;
    return off * 0.060 * WAVING_STRENGTH * topFactor;
}

vec3 waveLeaves(vec3 worldPos, float time) {
    float t = time * WAVING_SPEED;
    vec3 p = worldPos;
    vec3 off = vec3(sin(t * 1.2 + p.x + p.z),
                    sin(t * 1.6 + p.y + p.x) * 0.6,
                    cos(t * 1.4 + p.z + p.y));
    return off * 0.035 * WAVING_STRENGTH;
}

// Vertical displacement of the water surface in world units.
float waterWaveHeight(vec2 worldXZ, float time) {
    float t = time * 0.9;
    float h = 0.0;
    h += sin(worldXZ.x * 0.45 + t * 1.10) * 0.50;
    h += sin(worldXZ.y * 0.39 - t * 1.30) * 0.50;
    h += sin(dot(worldXZ, vec2(0.21, -0.27)) + t * 0.80) * 0.35;
    h += valueNoise(worldXZ * 0.25 + vec2(t * 0.10)) - 0.5;
    return h * WATER_WAVE_HEIGHT;
}

// Analytic water normal from the wave field (finite differences).
vec3 waterWaveNormal(vec2 worldXZ, float time) {
    float e = 0.20;
    float h0 = waterWaveHeight(worldXZ, time);
    float hx = waterWaveHeight(worldXZ + vec2(e, 0.0), time);
    float hz = waterWaveHeight(worldXZ + vec2(0.0, e), time);
    vec3 n = normalize(vec3(-(hx - h0) / e, 1.0, -(hz - h0) / e));
    return n;
}

#endif // WAVING_GLSL
