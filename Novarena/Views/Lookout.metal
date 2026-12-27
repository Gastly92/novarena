#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

// Coordinates in the original Spire art.
constant float2 art = float2(887, 1774);

static float maskAt(
  texture2d<half> mask, float2 point
) {
  constexpr sampler linear(
    filter::linear, address::clamp_to_zero
  );
  return float(
    mask.sample(linear, point / art).a
  );
}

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

// Fixed in Spire coordinates so the sky
// stays put as the foreground crosses it.
static float seedAt(float2 cell) {
  float3 v = fract(cell.xyx * 0.1031f);
  v += dot(v, v.yzx + 33.33f);
  return fract((v.x + v.y) * v.z);
}

static float cloud(float2 point) {
  float2 c = floor(point);
  float2 f = fract(point);
  f = f * f * (3 - 2 * f);
  float a = mix(
    seedAt(c), seedAt(c + float2(1, 0)), f.x
  );
  float b = mix(
    seedAt(c + float2(0, 1)),
    seedAt(c + float2(1, 1)), f.x
  );
  return mix(a, b, f.y);
}

static float dust(float2 point) {
  float2 cell = floor(point);
  float2 star = float2(
    seedAt(cell), seedAt(cell + 14)
  );
  float2 d = fract(point) - 0.15f
    - star * 0.7f;
  float r = dot(d, d);
  float power = seedAt(cell + 57);
  return power * power * (
    exp(-850 * r) + 0.16f * exp(-62 * r)
  );
}

static half4 spaceBehind(float2 p) {
  // Follow the diagonal gas bands to
  // the left of the floating arena.
  float2 uv = float2(p.x, p.y + 0.52f * p.x);
  float mist = cloud(uv / float2(79, 37))
    + 0.5f * cloud(uv / 16)
    + 0.25f * cloud(uv / 5);
  float y = uv.y + 40 * (mist - 0.9f);
  float violet = exp(-abs(y - 1250) / 53);
  float blue = exp(-abs(y - 1350) / 38);
  float3 sky = float3(19, 15, 47)
    + mist * float3(16, 10, 29);
  sky += mist * mist * (
    violet * float3(90, 30, 112)
    + blue * float3(17, 92, 119)
  );
  float light = dust(p / 28)
    + 0.42f * dust(p / 13);
  sky += light * float3(215, 224, 255);
  return half4(half3(sky / 255), 1);
}

[[ stitchable ]] half4 lookout(
  float2 pos, SwiftUI::Layer layer,
  float2 size, texture2d<half> mask,
  float zoom, float slide, float phase
) {
  float2 unit = size / art;
  float2 p = pos / unit;
  half4 base = layer.sample(pos);
  if (p.x > 460 || p.y < 890
      || p.y > 1660) {
    return base;
  }

  if (zoom == 1) {
    float wave = breeze(p, phase);
    return layer.sample(
      pos - float2(0, wave * unit.y)
    );
  }

  float2 anchor = float2(0, 1480);
  float2 local = p + float2(slide, 0);
  float2 q = anchor
    + (local - anchor) / zoom;
  q.y -= breeze(q, phase);
  float cover = maskAt(mask, q);
  // Keep the sky wider than the ledge.
  float top = 990 - 56 * smoothstep(
    88.0, 158.0, p.x
  );
  float right = 285 + 125 * smoothstep(
    1010.0, 1170.0, p.y
  );
  float bottom = 1590 - p.x * 0.66f;
  float edge = min(
    min(p.y - top, bottom - p.y),
    right - p.x
  );
  float fill = smoothstep(-43.0, 0.0, edge);
  // Restore nearby details as the ledge
  // covers the replacement sky.
  float old = maskAt(mask, p);
  float openSky = smoothstep(
    0.0, 80.0, slide
  );
  fill *= mix(old, 1.0f, openSky);
  fill *= smoothstep(0.0, 1.5, slide);
  half4 back = mix(
    base, spaceBehind(p), half(fill)
  );
  if (cover <= 0) {
    return back;
  }
  half4 hero = layer.sample(q * unit);
  return mix(back, hero, half(cover));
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
