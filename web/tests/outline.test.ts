import type { Curve, ShapePath, Vector2 } from 'three'
import { SVGLoader } from 'three/examples/jsm/loaders/SVGLoader.js'
import { expect, test } from 'vitest'
import { load } from '../src/lib/arena'
import { outline } from '../src/ring/outline'
import { published } from './page'

/** Every path in the page's data, wherever it is. */
function paths(v: unknown, found = new Set<string>()): Set<string> {
  if (typeof v === 'string') { if (/^[Mm]\s*-?[\d.]/.test(v)) found.add(v) } else if (v && typeof v === 'object') Object.values(v).forEach((each) => paths(each, found))
  return found
}
const ODD = ['M2 2h8v8H2zl3 3v4zM20 20a4 2 30 0 1-6 3 4 4 0 014 4', 'M1 1Q4 0 6 4T12 3t4-2S20 8 18 12s-1e1.5-3 4', 'm3 3 4 0 0 4zm1 1h2v2zM.5.5-.5-.5 1-1z', 'M4 4A0 3 0 0 1 9 9A3 3 0 1 0 9 9A1 1 0 1 1 20 9']

test('an outline is read the way the loader of three.js reads it', () => {
  const all = [...paths(load(published()).fighters), ...ODD]
  expect(all.length).toBeGreaterThan(40)
  /** Three spots on every curve. Where an arc starts a hair away from the last point, three.js puts in a line of no length. */
  const spots = (p: ShapePath) => p.subPaths.map((s) => s.curves.filter((c) => c.getLength() > 1e-6).flatMap((c) => [0, 0.4, 1].flatMap((t) => (c as Curve<Vector2>).getPoint(t).toArray().map((v) => +v.toFixed(6) + 0))))
  for (const d of all) {
    const theirs = new SVGLoader().parse(`<svg xmlns="http://www.w3.org/2000/svg"><path d="${d}"/></svg>`).paths[0]!
    const ours = outline(d)
    expect(ours.subPaths.map((s) => s.autoClose), d.slice(0, 60)).toEqual(theirs.subPaths.map((s) => s.autoClose))
    const [a, b] = [spots(ours), spots(theirs)]
    a.forEach((s, i) => s.forEach((v, k) => { if (!(Math.abs(v - b[i]![k]!) < 1e-5)) throw new Error(`${d.slice(0, 60)}: ${v} is not ${b[i]![k]}`) }))
    expect(a.map((s) => s.length)).toEqual(b.map((s) => s.length))
  }
  expect(outline('M0 0h9v9z', true).userData.style).toEqual({ fillRule: 'evenodd' })
})
