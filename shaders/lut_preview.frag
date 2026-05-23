#include <flutter/runtime_effect.glsl>

// Render area size in physical pixels.
// Must be set to logicalSize * devicePixelRatio.
uniform vec2 uSize;
uniform float uLutSize;

// Source image (original photo)
uniform sampler2D uImage;
// LUT 2D texture atlas
uniform sampler2D uLutTexture;

out vec4 fragColor;

void main() {
  // UV coords in [0,1] — FlutterFragCoord is in physical pixels
  vec2 uv = FlutterFragCoord().xy / uSize;

  // Sample source image at UV
  vec4 color = texture(uImage, uv);
  vec3 srgb = color.rgb;

  // LUT 3D lookup via 2D atlas
  float gridSize = ceil(sqrt(uLutSize));
  float maxIndex = uLutSize - 1.0;
  float blueF = srgb.b * maxIndex;
  float slice0 = floor(blueF);

  // Positions of two adjacent blue slices in the atlas
  vec2 quad1 = vec2(
    mod(slice0, gridSize) / gridSize,
    floor(slice0 / gridSize) / gridSize
  );
  vec2 quad2 = vec2(
    mod(slice0 + 1.0, gridSize) / gridSize,
    floor((slice0 + 1.0) / gridSize) / gridSize
  );

  float cellSize = 1.0 / gridSize;
  float atlasSize = gridSize * uLutSize; // atlas width in pixels
  float halfPx = 0.5 / atlasSize;

  // UV within cell, with half-pixel offset to avoid sampling at cell boundaries
  vec2 inCell = vec2(
    srgb.r * (cellSize - 1.0 / atlasSize),
    srgb.g * (cellSize - 1.0 / atlasSize)
  );

  vec2 texPos1 = quad1 + halfPx + inCell;
  vec2 texPos2 = quad2 + halfPx + inCell;

  vec4 c1 = texture(uLutTexture, texPos1);
  vec4 c2 = texture(uLutTexture, texPos2);

  // Interpolate between two blue slices
  vec3 mapped = mix(c1.rgb, c2.rgb, fract(blueF));

  fragColor = vec4(mapped, color.a);
}
