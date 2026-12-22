"""A neutral fitting model, not game art."""

# Centre and radii in model space.
PARTS = (
  (0, 0, 1.45, .82, .78, .76),
  (0, -.16, 2.85, .94, .85, .91),
  (-1, .25, 3.45, .61, .23, .73),
  (1, .25, 3.45, .61, .23, .73),
  (-.64, 0, .49, .38, .59, .49),
  (.64, 0, .49, .38, .59, .49),
  (-1.34, -.65, 2, .22, .2, 1),
  (1.32, -.68, 1.6, .86, .18, 1),
)


def starter():
  """Make eight unconnected octahedra."""
  rows, faces = [], []
  for key, part in enumerate(PARTS):
    start = len(rows)
    for axis, sign in (
      (0, 1), (1, 1), (0, -1), (1, -1),
      (2, 1), (2, -1),
    ):
      point = list(part[:3])
      point[axis] += sign * part[axis + 3]
      pos = [round(x * 6000) for x in point]
      normal = [0, 0, 0]
      normal[axis] = 127 * sign
      color = (90 + key * 20, 150, 210, 0)
      rows.append((
        *pos, *normal, *color, key, 0, 0
      ))
    for i in range(4):
      a = start + i
      b = start + (i + 1) % 4
      faces.append((a, b, start + 4))
      faces.append((b, a, start + 5))
  return rows, faces, []
