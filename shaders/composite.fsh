#version 120
#extension GL_ARB_shader_texture_lod : enable
/* Noni's Shaders - composite: bloom bright-pass (-> colortex3) and a temporally
   smoothed auto-exposure value (-> colortex4, persistent buffer). */

#include "/lib/settings.glsl"
#include "/lib/util.glsl"

uniform sampler2D colortex0; // HDR scene (mipmapped)
uniform sampler2D colortex4; // exposure feedback (previous frame)

uniform float viewWidth;
uniform float viewHeight;
uniform float frameTime;

varying vec2 texcoord;

// ---- Iris/OptiFine buffer + shadow configuration (parsed from these consts) ----
const bool colortex4Clear = false;   // persistent feedback for auto-exposure
#ifdef AUTO_EXPOSURE
const bool colortex0MipmapEnabled = true; // average luminance for auto-exposure
#endif

const int   shadowMapResolution    = SHADOW_RESOLUTION;
const float shadowDistance         = SHADOW_DISTANCE;
const bool  shadowHardwareFiltering = false;
const float sunPathRotation        = -30.0; // tilt the sun arc for livelier shadows

/* DRAWBUFFERS:34 */
void main() {
    // ---- Bloom bright pass with a soft knee ----
    vec3 c = texture2D(colortex0, texcoord).rgb;
    float l = luma(c);
    float knee = smoothstep(0.55, 1.05, l);
    vec3 bloomSrc = c * knee;

    // ---- Auto exposure (read whole-screen average from top mip) ----
    float exposure = 1.0;
#ifdef AUTO_EXPOSURE
    float lod = log2(max(viewWidth, viewHeight));
    float avgL = max(luma(texture2DLod(colortex0, vec2(0.5), lod).rgb), 1e-4);
    float target = clamp(0.50 / avgL, EXPOSURE_MIN, EXPOSURE_MAX);

    float prev = texture2D(colortex4, vec2(0.5)).r;
    if (prev <= 0.0 || prev > 1000.0) prev = target; // first frame / garbage guard
    float blend = saturate(frameTime * EXPOSURE_SPEED);
    exposure = clamp(mix(prev, target, blend), EXPOSURE_MIN, EXPOSURE_MAX);
#endif

    gl_FragData[0] = vec4(bloomSrc, 1.0);     // colortex3
    gl_FragData[1] = vec4(exposure);          // colortex4
}
