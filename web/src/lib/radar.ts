export const RADIUS = 160

export function point(axis: number, reach: number): [number, number] {
  const angle = (Math.PI * (60 * axis - 90)) / 180
  return [RADIUS * reach * Math.cos(angle), RADIUS * reach * Math.sin(angle)]
}

const list = (points: readonly (readonly [number, number])[]) => points.map((p) => p.map((v) => v.toFixed(1)).join(',')).join(' ')

/** Six reaches as an SVG point list. */
export const outline = (reaches: readonly number[]) => list(reaches.map((r, i) => point(i, r)))

/** One axis's share of the hexagon, from the centre to halfway along both sides. */
export function territory(axis: number): string {
  const [a, b, c] = [axis - 1, axis, axis + 1].map((i) => point(i, 1)) as [[number, number], [number, number], [number, number]]
  return list([[0, 0], [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2], b, [(b[0] + c[0]) / 2, (b[1] + c[1]) / 2]])
}

/** Drawn in a 24 by 24 box. */
export const GLYPHS: Readonly<Record<string, string>> = {
  expressiveness: 'M8 5C5 5 6 11 3.500 12 6 13 5 19 8 19M16 5C19 5 18 11 20.500 12 18 13 19 19 16 19M10 12h4',
  'dev-loop': 'M19 10A7.500 7.500 0 0 0 5.500 8M5 4v4.500h4.500M5 14A7.500 7.500 0 0 0 18.500 16M19 20v-4.500H14.500',
  startup: 'M12 3v8M7 6.500A7.500 7.500 0 1 0 17 6.500',
  peak: 'M13 2.500 5 13.500H11.500L10.500 21.500 19 10H12.500Z',
  memory: 'M7 7H17V17H7ZM10 3.500V7M14 3.500V7M10 17V20.500M14 17V20.500M3.500 10H7M3.500 14H7M17 10H20.500M17 14H20.500',
  disk: 'M12 3.500A8.500 8.500 0 1 0 12 20.500 8.500 8.500 0 0 0 12 3.500M12 10A2 2 0 1 0 12 14 2 2 0 0 0 12 10M12 6.500A5.500 5.500 0 0 1 17.500 12',
}
