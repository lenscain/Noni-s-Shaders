/*
    Noni's Shaders - util.glsl
    Math helpers, packing and noise. No global uniform dependencies so it
    can be safely included in any vertex or fragment stage.
*/

#ifndef UTIL_GLSL
#define UTIL_GLSL

#define PI 3.14159265358979
#define saturate(x) clamp(x, 0.0, 1.0)

// Rec.709 luminance
float luma(vec3 c) { return dot(c, vec3(0.2125, 0.7154, 0.0721)); }

// Cheap, stable hash noise (interleaved gradient noise). Great for
// dithering and for rotating PCF sample kernels per-pixel.
float ign(vec2 p) {
    return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715))));
}

// 2D value noise (smooth) for water/cloud variation.
float hash12(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

float valueNoise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = hash12(i);
    float b = hash12(i + vec2(1.0, 0.0));
    float c = hash12(i + vec2(0.0, 1.0));
    float d = hash12(i + vec2(1.0, 1.0));
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

//---------------------------------------------------------------------//
// Octahedral normal encoding: 3-component normal -> 2 channels in [0,1].
// Keeps the gbuffer small (normals + lightmap fit in one RGBA16 target).
//---------------------------------------------------------------------//
vec2 encodeNormal(vec3 n) {
    n /= (abs(n.x) + abs(n.y) + abs(n.z));
    vec2 enc = n.xy;
    if (n.z < 0.0) {
        enc = (1.0 - abs(enc.yx)) * vec2(enc.x >= 0.0 ? 1.0 : -1.0,
                                         enc.y >= 0.0 ? 1.0 : -1.0);
    }
    return enc * 0.5 + 0.5;
}

vec3 decodeNormal(vec2 f) {
    f = f * 2.0 - 1.0;
    vec3 n = vec3(f.x, f.y, 1.0 - abs(f.x) - abs(f.y));
    float t = saturate(-n.z);
    n.x += n.x >= 0.0 ? -t : t;
    n.y += n.y >= 0.0 ? -t : t;
    return normalize(n);
}

//---------------------------------------------------------------------//
// Position reconstruction helpers (clip/screen <-> view).
//---------------------------------------------------------------------//
vec3 screenToView(vec3 screenPos, mat4 projInv) {
    vec4 clip = vec4(screenPos * 2.0 - 1.0, 1.0);
    vec4 view = projInv * clip;
    return view.xyz / view.w;
}

vec3 viewToScreen(vec3 viewPos, mat4 proj) {
    vec4 clip = proj * vec4(viewPos, 1.0);
    return (clip.xyz / clip.w) * 0.5 + 0.5;
}

// Remap raw lightmap coords (from gl_TextureMatrix[1]*gl_MultiTexCoord1,
// which land in ~[1/32, 31/32]) into a clean [0,1] range.
vec2 fixLightmap(vec2 lm) {
    return saturate(lm * (33.05 / 32.0) - (1.05 / 32.0));
}

#endif // UTIL_GLSL
