#include <flutter/runtime_effect.glsl>

precision mediump float;

uniform sampler2D uTexture;
uniform float uLutSize;

out vec4 fragColor;

void main() {
    vec2 uv = FlutterFragCoord().xy / vec2(uLutSize, uLutSize);
    fragColor = texture(uTexture, uv);
}
