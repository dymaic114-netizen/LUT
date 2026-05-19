#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uLutSize;
uniform sampler2D uImage;
uniform sampler2D uLutTexture;

out vec4 fragColor;

void main() {
  vec2 uv = FlutterFragCoord().xy / uSize;
  vec4 color = texture(uImage, uv);

  vec3 srgbColor = color.rgb;

  float gridSize = ceil(sqrt(uLutSize));
  float maxIndex = uLutSize - 1.0;
  float blueColor = srgbColor.b * maxIndex;
  float slice = floor(blueColor);

  vec2 quad1 = vec2(
    mod(slice, gridSize) / gridSize,
    floor(slice / gridSize) / gridSize
  );
  vec2 quad2 = vec2(
    mod(slice + 1.0, gridSize) / gridSize,
    floor((slice + 1.0) / gridSize) / gridSize
  );

  float cellSize = 1.0 / gridSize;
  float textureSize = gridSize * uLutSize;
  float halfPixel = 0.5 / textureSize;

  vec2 texPos1 = quad1 + halfPixel + vec2(
    srgbColor.r * (cellSize - 1.0 / textureSize),
    srgbColor.g * (cellSize - 1.0 / textureSize)
  );
  vec2 texPos2 = quad2 + halfPixel + vec2(
    srgbColor.r * (cellSize - 1.0 / textureSize),
    srgbColor.g * (cellSize - 1.0 / textureSize)
  );

  vec4 newColor1 = texture(uLutTexture, texPos1);
  vec4 newColor2 = texture(uLutTexture, texPos2);
  vec3 lutResult = mix(newColor1.rgb, newColor2.rgb, fract(blueColor));

  fragColor = vec4(lutResult, color.a);
}
