#version 120
/* Noni's Shaders - gbuffers_terrain: lit terrain with waving foliage
   (also used by block, damagedblock via Iris fallback chain) */

#include "/lib/settings.glsl"
#include "/lib/util.glsl"
#include "/lib/waving.glsl"

attribute vec4 mc_Entity;
attribute vec3 at_midBlock;

varying vec2 texcoord;
varying vec2 lmcoord;
varying vec4 vColor;
varying vec3 normalW;
varying vec3 feetPlayerPos;

uniform mat4 gbufferModelView;
uniform mat4 gbufferModelViewInverse;
uniform vec3 cameraPosition;
uniform float frameTimeCounter;

void main() {
    vec4 viewPos = gl_ModelViewMatrix * gl_Vertex;
    feetPlayerPos = (gbufferModelViewInverse * viewPos).xyz;
    vec3 worldPos = feetPlayerPos + cameraPosition;

    int id = int(mc_Entity.x + 0.5);
    vec3 wave = vec3(0.0);

    // topFactor: 0 at the rooted base, 1 at the free tip of the block.
    float topFactor = saturate(0.5 - at_midBlock.y / 64.0);

#ifdef WAVING_PLANTS
    if (id == 10000) wave = wavePlant(worldPos, frameTimeCounter, topFactor);
#endif
#ifdef WAVING_LEAVES
    if (id == 10001) wave = waveLeaves(worldPos, frameTimeCounter);
#endif

    viewPos.xyz += mat3(gbufferModelView) * wave;
    feetPlayerPos += wave;

    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmcoord  = fixLightmap((gl_TextureMatrix[1] * gl_MultiTexCoord1).xy);
    vColor   = gl_Color;
    normalW  = normalize(mat3(gbufferModelViewInverse) * (gl_NormalMatrix * gl_Normal));

    gl_Position = gl_ProjectionMatrix * viewPos;
}
