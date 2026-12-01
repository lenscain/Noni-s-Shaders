/*
    Noni's Shaders - settings.glsl
    Central configuration. Every value here is exposed in the in-game
    "Shader Packs" settings screen through shaders.properties.

    Design goal: spectacular look with a low performance footprint, tuned
    for mid-range GPUs (AMD RX Polaris and newer, modern Intel iGPU/Arc,
    NVIDIA Maxwell and newer). Written against the Iris/OptiFine spec for
    Minecraft Java Edition 1.21.x.
*/

#ifndef SETTINGS_GLSL
#define SETTINGS_GLSL

//============================ QUALITY PRESET ============================//
// 0 = Potato, 1 = Low, 2 = Medium (default), 3 = High
#define QUALITY 2 // [0 1 2 3]

//============================ SHADOWS ==================================//
#define SHADOWS                 // Enable directional sun/moon shadows
#define SHADOW_RESOLUTION 2048  // [1024 1536 2048 3072 4096]
#define SHADOW_DISTANCE 160.0   // [96.0 128.0 160.0 192.0 256.0]
#define SHADOW_DISTORTION 0.92  // [0.85 0.88 0.90 0.92 0.95] Higher = sharper near shadows
#define SHADOW_SOFTNESS 1       // [0 1 2 3] PCF radius (0 = hard shadows)
#define SHADOW_BIAS 0.0009      // [0.0005 0.0007 0.0009 0.0012 0.0016]

//============================ LIGHTING =================================//
#define SUN_INTENSITY 1.55      // [1.0 1.25 1.4 1.55 1.7 1.9 2.2]
#define SKY_AMBIENT 0.34        // [0.2 0.26 0.3 0.34 0.4 0.5]
#define BLOCKLIGHT_INTENSITY 1.20 // [0.8 1.0 1.1 1.2 1.35 1.5]
#define BLOCKLIGHT_TEMPERATURE 0.55 // [0.0 0.25 0.4 0.55 0.7 0.85] 0 = white, 1 = warm
#define MINIMUM_LIGHT 0.025     // [0.0 0.015 0.025 0.04 0.06] Avoids pitch black caves

//============================ WATER ====================================//
#define WATER_WAVES             // Animated water surface
#define WATER_WAVE_HEIGHT 0.045 // [0.0 0.02 0.03 0.045 0.06 0.08]
#define WATER_NORMALS           // Procedural normal mapping on water
#define WATER_FRESNEL           // Sky reflection on water using fresnel
#define WATER_OPACITY 0.62      // [0.4 0.5 0.62 0.75 0.85]
#define WATER_FOG_DENSITY 0.18  // [0.0 0.1 0.18 0.28 0.4]

//============================ WAVING ===================================//
#define WAVING_PLANTS           // Grass, flowers, crops sway
#define WAVING_LEAVES           // Leaves sway
#define WAVING_STRENGTH 1.0     // [0.0 0.5 0.75 1.0 1.25 1.5]
#define WAVING_SPEED 1.0        // [0.5 0.75 1.0 1.25 1.5]

//============================ ATMOSPHERE ===============================//
#define FOG                     // Distance + height fog
#define FOG_DENSITY 1.0         // [0.0 0.5 0.75 1.0 1.25 1.5]
#define SKY_SATURATION 1.08     // [0.8 0.9 1.0 1.08 1.2 1.35]

//============================ POST-PROCESS =============================//
#define BLOOM                   // Soft glow on bright areas
#define BLOOM_STRENGTH 0.45     // [0.0 0.2 0.3 0.45 0.6 0.8]

//#define AUTO_EXPOSURE         // Adaptive eye exposure (mipmap based). Off by default
                                // for guaranteed stability; enable for dynamic eye adaption.
#define EXPOSURE 1.0            // [0.6 0.8 1.0 1.2 1.4] Manual exposure multiplier
#define EXPOSURE_SPEED 2.0      // [1.0 1.5 2.0 3.0 5.0]
#define EXPOSURE_MIN 0.35       // [0.2 0.3 0.35 0.45 0.6]
#define EXPOSURE_MAX 2.5        // [1.5 2.0 2.5 3.5 5.0]

// Tonemap operator: 0 = none(Reinhard), 1 = ACES filmic, 2 = Lottes
#define TONEMAP 1               // [0 1 2]

#define CONTRAST 1.04           // [0.9 0.95 1.0 1.04 1.1 1.2]
#define SATURATION 1.10         // [0.8 0.9 1.0 1.1 1.2 1.35]
#define VIBRANCE 0.12           // [0.0 0.06 0.12 0.2 0.3]
#define WHITE_BALANCE 0.0       // [-0.3 -0.15 0.0 0.15 0.3] Negative = cool, positive = warm

#define VIGNETTE                // Darken screen corners
#define VIGNETTE_STRENGTH 0.35  // [0.0 0.2 0.35 0.5 0.7]

#define DITHERING               // Removes color banding on gradients

//============================ INTERNAL =================================//
// Derived quality scalers (do not edit directly; driven by QUALITY).
#if QUALITY == 0
    #define PCF_SAMPLES 1
    #define BLOOM_PASSES 3
#elif QUALITY == 1
    #define PCF_SAMPLES 2
    #define BLOOM_PASSES 4
#elif QUALITY == 2
    #define PCF_SAMPLES 4
    #define BLOOM_PASSES 5
#else
    #define PCF_SAMPLES 6
    #define BLOOM_PASSES 6
#endif

#endif // SETTINGS_GLSL


#if QUALITY == 0
#define PCF_SAMPLES 4
#elif QUALITY == 1
#define PCF_SAMPLES 6
#elif QUALITY == 2
#define PCF_SAMPLES 8
#else
#define PCF_SAMPLES 12
#endif
