#version 460 core
#include <flutter/runtime_effect.glsl>

uniform vec2 uResolution;      // floats 0, 1
uniform vec4 uColorLight;      // floats 2, 3, 4, 5 (Active palette background)
uniform vec4 uColorDark;       // floats 6, 7, 8, 9 (Active palette foreground/ink)
uniform float uLuminanceBias;  // float 10 (OS_LUMINANCE offset: -0.35 to +0.35)
uniform sampler2D uTexture;    // sampler 0 (Off-screen Flame scene texture)

out vec4 fragColor;

float bayer4x4(ivec2 p) {
    // SkSL does not support bitwise operators (&). Compute modulo via float mod().
    int x = int(mod(float(p.x), 4.0));
    int y = int(mod(float(p.y), 4.0));
    int index = y * 4 + x;
    if (index == 0)  return 0.0 / 16.0;
    if (index == 1)  return 8.0 / 16.0;
    if (index == 2)  return 2.0 / 16.0;
    if (index == 3)  return 10.0 / 16.0;
    if (index == 4)  return 12.0 / 16.0;
    if (index == 5)  return 4.0 / 16.0;
    if (index == 6)  return 14.0 / 16.0;
    if (index == 7)  return 6.0 / 16.0;
    if (index == 8)  return 3.0 / 16.0;
    if (index == 9)  return 11.0 / 16.0;
    if (index == 10) return 1.0 / 16.0;
    if (index == 11) return 9.0 / 16.0;
    if (index == 12) return 15.0 / 16.0;
    if (index == 13) return 7.0 / 16.0;
    if (index == 14) return 13.0 / 16.0;
    return 5.0 / 16.0;
}

void main() {
    vec2 fragCoord = FlutterFragCoord().xy;
    vec2 safeRes = max(uResolution, vec2(1.0, 1.0));
    vec2 uv = fragCoord / safeRes;
    vec4 texColor = texture(uTexture, uv);

    // Transparent pixels map cleanly to uColorLight
    if (texColor.a < 0.1) {
        fragColor = uColorLight;
        return;
    }

    // Perceived luminance + diagnostic OS_LUMINANCE bias
    float luminance = clamp(
        dot(texColor.rgb, vec3(0.299, 0.587, 0.114)) + uLuminanceBias,
        0.0,
        1.0
    );

    // Screen-space virtual 256x256 pixel coordinates for chunky 1-bit dithering
    ivec2 virtualPixel = ivec2(floor(uv * 256.0));
    float threshold = bayer4x4(virtualPixel);

    if (luminance > threshold) {
        fragColor = uColorLight;
    } else {
        fragColor = uColorDark;
    }
}
