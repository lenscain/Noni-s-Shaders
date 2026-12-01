#version 120
/* Noni's Shaders - shadow pass: renders scene depth from the light's view.
   Foliage waving is matched here so moving plants cast moving shadows. */

#include "/lib/settings.glsl"
#include "/lib/util.glsl"
#include "/lib/waving.glsl"
#include "/lib/shadows.glsl"

attribute vec4 mc_Entity;
attribute vec3 at_midBlock;

varying vec2 texcoord;
varying vec4 vColor;

uniform mat4 shadowModelView;
uniform mat4 shadowModelViewInverse;
uniform vec3 cameraPosition;
uniform float frameTimeCounter;

void main() {
    vec4 viewPos = gl_ModelViewMatrix * gl_Vertex;        // shadow-view space
    vec3 worldPos = (shadowModelViewInverse * viewPos).xyz + cameraPosition;

    int id = int(mc_Entity.x + 0.5);
    vec3 wave = vec3(0.0);
    float topFactor = saturate(0.5 - at_midBlock.y / 64.0);

#ifdef WAVING_PLANTS
    if (id == 10000) wave = wavePlant(worldPos, frameTimeCounter, topFactor);
#endif
#ifdef WAVING_LEAVES
    if (id == 10001) wave = waveLeaves(worldPos, frameTimeCounter);
#endif
#ifdef WATER_WAVES
    if (id == 10005) wave = vec3(0.0, waterWaveHeight(worldPos.xz, frameTimeCounter), 0.0);
#endif

    viewPos.xyz += mat3(shadowModelView) * wave;

    gl_Position = gl_ProjectionMatrix * viewPos;
    gl_Position.xyz = distortShadowClip(gl_Position.xyz);

    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    vColor = gl_Color;
}
