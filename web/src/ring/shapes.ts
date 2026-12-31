import { BoxGeometry, CatmullRomCurve3, ExtrudeGeometry, LatheGeometry, Shape, ShapeGeometry, SphereGeometry, TubeGeometry, Vector2, Vector3 } from 'three'
import { SVGLoader } from 'three/examples/jsm/loaders/SVGLoader.js'

/** The fighters are drawn in the same box as FighterSprite. One of its units is 0.01 here, and its feet are at 0. */
export const at = (x: number, y: number, z = 0) => new Vector3((x - 100) / 100, (194 - y) / 100, z)

/** A path from an SVG file, as a solid with soft edges. y points up afterwards. */
export function solid(path: string, { scale, depth, bevel = 0, curve = 8, even = false }: { scale: number; depth: number; bevel?: number; curve?: number; even?: boolean }) {
  const svg = new SVGLoader().parse(`<svg xmlns="http://www.w3.org/2000/svg"><path ${even ? 'fill-rule="evenodd"' : ''} d="${path}"/></svg>`)
  const shapes = svg.paths.flatMap((p) => SVGLoader.createShapes(p))
  const g = new ExtrudeGeometry(shapes, { depth: depth / scale, bevelEnabled: bevel > 0, bevelSize: bevel / scale, bevelThickness: bevel / scale, bevelOffset: -bevel / scale / 2, bevelSegments: 4, curveSegments: curve })
  // Half a turn keeps the faces the right way out. A mirror would not.
  return g.scale(scale, scale, scale).rotateX(Math.PI)
}

/** The same path as a flat picture, sharp at any size. `size` is how wide its 24 by 24 grid gets. */
export function printed(path: string, size: number) {
  const svg = new SVGLoader().parse(`<svg xmlns="http://www.w3.org/2000/svg"><path fill-rule="evenodd" d="${path}"/></svg>`)
  const s = size / 24
  const g = new ShapeGeometry(svg.paths.flatMap((p) => SVGLoader.createShapes(p)), 24).translate(-12, -12, 0).scale(s, -s, s)
  // Turning y around turns every triangle around too, so turn them back to face you.
  g.index!.array.reverse()
  return g
}

export function slab(w: number, h: number, r: number, depth: number, bevel: number) {
  const [x, y] = [w / 2 - bevel, h / 2 - bevel]
  const c = r - bevel
  const s = new Shape()
  s.moveTo(-x + c, -y).lineTo(x - c, -y).absarc(x - c, -y + c, c, -Math.PI / 2, 0, false)
  s.lineTo(x, y - c).absarc(x - c, y - c, c, 0, Math.PI / 2, false)
  s.lineTo(-x + c, y).absarc(-x + c, y - c, c, Math.PI / 2, Math.PI, false)
  s.lineTo(-x, -y + c).absarc(-x + c, -y + c, c, Math.PI, Math.PI * 1.5, false)
  return new ExtrudeGeometry(s, { depth: depth - bevel * 2, bevelEnabled: true, bevelSize: bevel, bevelThickness: bevel, bevelSegments: 6, curveSegments: 14 }).translate(0, 0, -depth / 2 + bevel)
}

/** A tube that ends in a point. */
export function horn(points: Vector3[], thick: number) {
  const curve = new CatmullRomCurve3(points)
  const [long, round] = [24, 12]
  const g = new TubeGeometry(curve, long, thick, round)
  const spots = g.attributes.position!
  const p = new Vector3()
  for (let i = 0; i < spots.count; i++) {
    const t = Math.floor(i / (round + 1)) / long
    const mid = curve.getPointAt(t)
    p.fromBufferAttribute(spots, i).sub(mid).multiplyScalar(1 - t * 0.94).add(mid)
    spots.setXYZ(i, p.x, p.y, p.z)
  }
  g.computeVertexNormals()
  return g
}

/** A soft square, like a cushion: the shape of an app icon, puffed up. A higher `flat` makes the front flatter. */
export function pillow(w: number, h: number, d: number, flat = 4, square = 5.5) {
  const g = new BoxGeometry(2, 2, 2, 44, 44, 16)
  const [spots, faces] = [g.attributes.position!, g.attributes.normal!]
  const p = new Vector3()
  const up = (v: number, n: number) => Math.sign(v) * Math.abs(v) ** n
  for (let i = 0; i < spots.count; i++) {
    p.fromBufferAttribute(spots, i)
    const s = (Math.abs(p.x) ** square + Math.abs(p.y) ** square) ** (1 / square)
    const r = (s ** flat + Math.abs(p.z) ** flat) ** (1 / flat)
    p.divideScalar(r)
    spots.setXYZ(i, p.x * w / 2, p.y * h / 2, p.z * d / 2)
    // The slope of the formula is the normal, so the shine is perfectly smooth.
    const e = Math.max(1e-6, s / r) ** (flat - square)
    p.set(e * up(p.x, square - 1) / w, e * up(p.y, square - 1) / h, up(p.z, flat - 1) / d).normalize()
    faces.setXYZ(i, p.x, p.y, p.z)
  }
  return g
}

/** A smooth solid around the y axis, from [radius, height] pairs. */
export function turned(points: [number, number][], round = 28) {
  const curve = new CatmullRomCurve3(points.map(([r, y]) => new Vector3(r, y)), false, 'catmullrom', 0.35)
  return new LatheGeometry(curve.getPoints(points.length * 6).map((p) => new Vector2(Math.max(0, p.x), p.y)), round)
}

/** An arm or a leg with a little muscle in it, from 0 up to `long`. */
export function limb(long: number, from: number, to: number) {
  const mid = Math.max(from, to) * 1.06
  return turned([[0, -from], [from * 0.72, -from * 0.7], [from, 0], [mid, long * 0.35], [(from + to) / 2, long * 0.7], [to, long], [to * 0.72, long + to * 0.7], [0, long + to]], 22)
}

/** Pushes the points of a ball around. Good for anything a hand or a foot goes into. */
export function sculpt(change: (p: Vector3) => void, round = 36) {
  const g = new SphereGeometry(1, round, Math.round(round * 0.7))
  const spots = g.attributes.position!
  const p = new Vector3()
  for (let i = 0; i < spots.count; i++) {
    change(p.fromBufferAttribute(spots, i))
    spots.setXYZ(i, p.x, p.y, p.z)
  }
  g.computeVertexNormals()
  return g
}
