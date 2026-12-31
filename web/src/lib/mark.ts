import { DARK_INK, isLight, mix } from './color'
import type { Fighter } from './types'

/** What a fighter wears until it has a logo. */
export function monogram(name: string): string {
  const letters = [...name].filter((c) => /[\p{L}\p{N}]/u.test(c)).slice(0, 2)
  return letters.length ? letters[0]!.toUpperCase() + (letters[1] ?? '').toLowerCase() : '?'
}

/** The entry's own mark, or its initials until it brings one. A recolour touches only the part that carries the brand colour. */
export function markPaint({ logo, color, own }: Fighter): { tile: string; ink: string } {
  if (!logo) return { tile: mix(color, '#000000', 0.2), ink: isLight(color) ? DARK_INK : '#f0ecf2' }
  if (color === own) return logo
  if (logo.paint === 'ink') return { tile: logo.tile, ink: color }
  return { tile: mix(color, '#000000', 0.2), ink: isLight(color) ? DARK_INK : logo.ink }
}
/** The pieces of the mark and their colours, in the order they are painted. Most marks are one piece in one colour. */
export const markParts = (f: Fighter): [color: string, path: string][] => (f.logo ? f.logo.parts ?? [[markPaint(f).ink, f.logo.path]] : [])
