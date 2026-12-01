#version 120
#extension GL_ARB_shader_texture_lod : enable
/* Noni's Shaders - final: combine bloom, expose, tonemap, color grade, output. */

#include "/lib/settings.glsl"
#include "/lib/util.glsl"
#include "/lib/tonemap.glsl"

uniform sampler2D colortex0; // HDR scene
uniform sampler2D colortex3; // bloom source (mipmapped)
uniform sampler2D colortex4; // exposure
uniform sampler2D depthtex0; // scene depth (for underwater fog)

uniform int isEyeInWater;    // 0 none, 1 water, 2 lava, 3 powder snow
uniform mat4 gbufferProjectionInverse;

varying vec2 texcoord;

// Generate mipmaps of the bloom buffer before this pass reads them.
const bool colortex3MipmapEnabled = true;

vec3 gatherBloom(vec2 uv) {
    vec3 sum = vec3(0.0);
    float wsum = 0.0;
    for (int i = 1; i <= BLOOM_PASSES; i++) {
        float w = 1.0 / float(i);
        sum += texture2DLod(colortex3, uv, float(i)).rgb * w;
        wsum += w;
    }
    return sum / max(wsum, 1e-4);
}

void main() {
    vec3 scene = texture2D(colortex0, texcoord).rgb;

#ifdef BLOOM
    scene += gatherBloom(texcoord) * BLOOM_STRENGTH;
#endif

    // Volumetric-ish fog when the eye is submerged in water or lava.
    if (isEyeInWater == 1 || isEyeInWater == 2) {
        float depth = texture2D(depthtex0, texcoord).r;
        vec3 viewPos = screenToView(vec3(texcoord, depth), gbufferProjectionInverse);
        float dist = length(viewPos);
        if (isEyeInWater == 1) {
            float fogF = saturate(1.0 - exp(-dist * WATER_FOG_DENSITY * 0.18));
            scene = mix(scene, vec3(0.04, 0.20, 0.28), fogF);
        } else {
            float fogF = saturate(1.0 - exp(-dist * 1.6));
            scene = mix(scene, vec3(1.40, 0.42, 0.06), fogF);
        }
    }

    float exposure = EXPOSURE;
#ifdef AUTO_EXPOSURE
    exposure *= texture2D(colortex4, vec2(0.5)).r;
#endif
    scene *= exposure;

    // Tonemap HDR -> LDR
    scene = applyTonemap(scene);

    // Film-style grade
    scene = applyWhiteBalance(scene, WHITE_BALANCE);
    scene = applyContrast(scene, CONTRAST);
    scene = applySaturation(scene, SATURATION);
    scene = applyVibrance(scene, VIBRANCE);

#ifdef VIGNETTE
    scene *= vignetteFactor(texcoord, VIGNETTE_STRENGTH);
#endif

#ifdef DITHERING
    scene = applyDither(scene, gl_FragCoord.xy);
#endif

    gl_FragColor = vec4(saturate(scene), 1.0);
}
