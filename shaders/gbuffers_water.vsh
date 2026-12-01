#version 120
/* Noni's Shaders - gbuffers_water: translucent (water, stained glass, ice...) */

#include "/lib/settings.glsl"
#include "/lib/util.glsl"
#include "/lib/waving.glsl"

attribute vec4 mc_Entity;

varying vec2 texcoord;
varying vec2 lmcoord;
varying vec4 vColor;
varying vec3 normalW;
varying vec3 feetPlayerPos;
varying float isWater;

uniform mat4 gbufferModelView;
uniform mat4 gbufferModelViewInverse;
uniform vec3 cameraPosition;
uniform float frameTimeCounter;

void main() {
    vec4 viewPos = gl_ModelViewMatrix * gl_Vertex;
    feetPlayerPos = (gbufferModelViewInverse * viewPos).xyz;
    vec3 worldPos = feetPlayerPos + cameraPosition;

    int id = int(mc_Entity.x + 0.5);
    isWater = float(id == 10005);

#ifdef WATER_WAVES
    if (isWater > 0.5) {
        float h = waterWaveHeight(worldPos.xz, frameTimeCounter);
        vec3 wave = vec3(0.0, h, 0.0);
        viewPos.xyz += mat3(gbufferModelView) * wave;
        feetPlayerPos += wave;
    }
#endif

    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmcoord  = fixLightmap((gl_TextureMatrix[1] * gl_MultiTexCoord1).xy);
    vColor   = gl_Color;
    normalW  = normalize(mat3(gbufferModelViewInverse) * (gl_NormalMatrix * gl_Normal));

    gl_Position = gl_ProjectionMatrix * viewPos;
}
