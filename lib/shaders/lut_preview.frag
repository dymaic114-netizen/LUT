#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uLutSize;
uniform sampler2D uImage;
uniform sampler2D uLutTexture;

out vec4 fragColor;

void main() {
  vec2 uv = FlutterFragCoord().xy / uSize;
  fragColor = texture(uImage, uv);
}
