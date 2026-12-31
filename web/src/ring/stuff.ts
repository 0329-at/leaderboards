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
  const grids = [44, 90].map((c) => ({ c, v: Float32Array.from({ length: c * c }, () => roll()) }))
  const ease = (t: number) => t * t * (3 - 2 * t)
  const d = new Uint8Array(n * n)
  for (let i = 0; i < n * n; i++) {
    let h = 0
    grids.forEach(({ c, v }, k) => {
      const [x, y] = [((i % n) / n) * c, (Math.floor(i / n) / n) * c]
      const [a, b] = [Math.floor(x), Math.floor(y)]
      const [u, w] = [ease(x - a), ease(y - b)]
      const at = (p: number, q: number) => v[(q % c) * c + (p % c)]!
      h += ((at(a, b) * (1 - u) + at(a + 1, b) * u) * (1 - w) + (at(a, b + 1) * (1 - u) + at(a + 1, b + 1) * u) * w) * (k ? 0.5 : 1)
    })
    d[i] = 255 * Math.min(1, Math.max(0, (h / 1.5 - 0.5) * 1.4 + 0.5))
  }
  grain = new DataTexture(d, n, n, RedFormat)
  grain.wrapS = grain.wrapT = RepeatWrapping
  grain.repeat.set(2, 2)
  grain.magFilter = LinearFilter
  grain.minFilter = LinearMipmapLinearFilter
  grain.generateMipmaps = true
  grain.needsUpdate = true
  return grain
}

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
