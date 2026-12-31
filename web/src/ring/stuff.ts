import { Color, DataTexture, LinearFilter, LinearMipmapLinearFilter, MeshPhysicalMaterial, RedFormat, RepeatWrapping } from 'three'
import type { MeshPhysicalMaterialParameters } from 'three'
import { mix } from '../lib/color'
import { dice } from './paint'

let grain: DataTexture | null = null
/** The surface of leather, as a height map. Every glove and boot shares it. */
function leather() {
  if (grain) return grain
  const n = 256
  const roll = dice(11)
  const high = new Float64Array(n * n)
  // Two layers of soft noise, a coarse one and a fine one at half the strength.
  for (const [c, much] of [[44, 1], [90, 0.5]] as const) {
    const v = Float32Array.from({ length: c * c }, () => roll())
    // Which two spots of the grid every pixel lies between, and how far along. It is the same across and down.
    const along = Array.from({ length: n }, (_, i) => {
      const from = Math.floor((i / n) * c)
      const t = (i / n) * c - from
      return { from: from % c, to: (from + 1) % c, t: t * t * (3 - 2 * t) }
    })
    for (let y = 0; y < n; y++) {
      const { from, to, t: w } = along[y]!
      for (let x = 0; x < n; x++) {
        const { from: a, to: b, t: u } = along[x]!
        const above = v[from * c + a]! * (1 - u) + v[from * c + b]! * u
        const below = v[to * c + a]! * (1 - u) + v[to * c + b]! * u
        high[y * n + x]! += (above * (1 - w) + below * w) * much
      }
    }
  }
  const d = Uint8Array.from(high, (h) => 255 * Math.min(1, Math.max(0, (h / 1.5 - 0.5) * 1.4 + 0.5)))
  grain = new DataTexture(d, n, n, RedFormat)
  grain.wrapS = grain.wrapT = RepeatWrapping
  grain.repeat.set(2, 2)
  grain.magFilter = LinearFilter
  grain.minFilter = LinearMipmapLinearFilter
  grain.generateMipmaps = true
  grain.needsUpdate = true
  return grain
}

/** For a renderer that stops, see keep.ts. */
export const releaseGrain = () => grain?.dispose()

type More = MeshPhysicalMaterialParameters
/** What fighters are made of. Everything follows from one colour, so a new language only brings its logo. */
/** For things printed on a surface: each layer wins from what is under it. */
export const onTop = (n: number) => ({ polygonOffset: true, polygonOffsetFactor: -2 * (n + 1), polygonOffsetUnits: -2 * (n + 1) })
export const STUFF = {
  /** A collectible toy: smooth, a little waxy, one gentle highlight. */
  vinyl: (color: string, more?: More) => new MeshPhysicalMaterial({ color, roughness: 0.4, clearcoat: 0.4, clearcoatRoughness: 0.32, sheen: 0.35, sheenRoughness: 0.5, sheenColor: new Color(mix(color, '#ffffff', 0.4)), ...more }),
  /** The box and the logo printed on it. Even and quiet, and part of the colour never leaves it, so a logo stays readable in any light. */
  print: (color: string, more?: More) => new MeshPhysicalMaterial({ color: new Color(color).multiplyScalar(0.62), roughness: 0.55, clearcoat: 0.2, clearcoatRoughness: 0.4, emissive: new Color(color), emissiveIntensity: 0.22, ...more }),
  leather: (color: string, more?: More) => new MeshPhysicalMaterial({ color, roughness: 0.44, clearcoat: 0.3, clearcoatRoughness: 0.36, bumpMap: leather(), bumpScale: 0.35, ...more }),
  cloth: (color: string, more?: More) => new MeshPhysicalMaterial({ color, roughness: 0.8, sheen: 0.5, sheenRoughness: 0.5, sheenColor: new Color(color), ...more }),
  rubber: (color: string, more?: More) => new MeshPhysicalMaterial({ color, roughness: 0.6, ...more }),
}
