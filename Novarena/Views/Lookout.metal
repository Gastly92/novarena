#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

// Coordinates in the original Spire art.
constant float2 art = float2(887, 1774);

// A wave travels from collar to hem.
// Taper before the shield and tail.
static float breeze(float2 p, float t) {
  float edge = 1 - smoothstep(
    32.0, 164.0, p.x
  );
  float band = smoothstep(986.0, 1010.0, p.y)
    * (1 - smoothstep(1080.0, 1144.0, p.y));
  float phase = t + p.x * 0.032
    + (p.y - 1040) * 0.012;
  return edge * band * (
    8 * sin(phase) + 3 * sin(2 * phase)
  );
}

[[ stitchable ]] half4 lookout(
  float2 pos, SwiftUI::Layer layer,
  float2 size, float phase
) {
  float2 unit = size / art;
  float wave = breeze(pos / unit, phase);
  return layer.sample(
    pos - float2(0, wave * unit.y)
  );
}

// A narrow sweep catches warm highlights.
// Different speeds break up the shimmer.
[[ stitchable ]] half4 glisten(
  float2 pos, half4 color,
  float4 bounds, float seconds
) {
  float2 uv = (pos - bounds.xy) / bounds.zw;
  float3 rgb = float3(color.rgb);
  float warm = smoothstep(
    0.0, 0.16, rgb.r - rgb.b
  );
  float bright = smoothstep(
    0.47, 0.92, min(rgb.r, rgb.g)
  );
  float phase = seconds * 1.04719755;
  float sweep = cos(
    18 * uv.x + 13 * uv.y - phase * 2
  );
  float spark = cos(
    43 * uv.y - 27 * uv.x + phase * 3
  );
  float light = smoothstep(
    0.84, 1.0, sweep
  ) * (0.6 + 0.4 * spark);
  float weight = bright * (0.3 + 0.7 * warm);
  return mix(
    color, half4(color.a),
    half(weight * light * 0.92)
  );
}
