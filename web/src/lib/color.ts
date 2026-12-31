type Triple = [number, number, number]

/** Below this OKLab distance two fighters are too alike to share a stage. */
const ALIKE = 0.13
const LIGHT = 0.78
export const DARK_INK = '#1a1626'

export const isHex = (text: string) => /^#[0-9a-f]{6}$/i.test(text)

export function rgb(hex: string): Triple {
  return [1, 3, 5].map((i) => parseInt(hex.slice(i, i + 2), 16)) as Triple
}

export function mix(hex: string, other: string, share: number): string {
  const b = rgb(other)
  return `#${rgb(hex).map((v, i) => Math.round(v * (1 - share) + b[i]! * share).toString(16).padStart(2, '0')).join('')}`
}

const linear = (v: number) => (v / 255 <= 0.04045 ? v / 255 / 12.92 : ((v / 255 + 0.055) / 1.055) ** 2.4)
/** Towards white the way light adds up, like three.js does it. */
export function lift(hex: string, share: number): string {
  const lit = rgb(hex).map(linear).map((v) => v + (1 - v) * share).map((v) => (v <= 0.0031308 ? v * 12.92 : 1.055 * v ** (1 / 2.4) - 0.055))
  return `#${lit.map((v) => Math.round(v * 255).toString(16).padStart(2, '0')).join('')}`
}

export function oklab(hex: string): Triple {
  const [r, g, b] = rgb(hex).map(linear) as Triple
  const l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)
  const m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b)
  const s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)
  return [
    0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s,
    1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s,
    0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s,
  ]
}

export function distance(a: string, b: string): number {
  const q = oklab(b)
  return Math.hypot(...oklab(a).map((v, i) => v - q[i]!))
}

export const isLight = (hex: string) => oklab(hex)[0] > LIGHT

/** The stylesheet lifts very dark colours and dims very pale ones. Compare what people will actually see. */
function seen(a: string, b: string): number {
  const [p, q] = [a, b].map((hex) => {
    const [l, x, y] = oklab(hex)
    return [Math.min(0.9, Math.max(0.64, l)), x, y]
  })
  return Math.hypot(...p!.map((v, i) => v - q![i]!))
}

/** Both corners wear their own colour. In a clash, player two gets a pale or deep version of its own, whichever stands out more. */
export function kits(one: string, two: string): [string, string] {
  if (seen(one, two) >= ALIKE) return [one, two]
  const [best] = [mix(two, '#ffffff', 0.68), mix(two, '#000000', 0.3)].sort((a, b) => seen(one, b) - seen(one, a))
  return [one, seen(one, best!) >= ALIKE ? best! : '#8f86b8']
}
