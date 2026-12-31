import { Group, Mesh, MeshBasicMaterial, PlaneGeometry } from 'three'
import type { BufferGeometry, Color, Material, Scene, Texture, Vector3 } from 'three'
import type { Balloon } from '../lib/types'
import { createBalloon } from './balloon'

/** Big enough to read, small enough to leave the fighters some room. */
const SIZE = 0.68

/** Comic balloons that hang in the scene. They pop up, bob after the speaker and swing when somebody gets hit. */
export function createTalk(scene: Scene, map: Texture) {
  const slots = [0, 1].map(() => ({ root: new Group(), live: false, grow: 0, v: 0, x: 0, y: 0, vx: 0, vy: 0, turn: 0, vt: 0, h: 0, w: 0, shake: 0 }))
  const root = new Group().add(...slots.map((s) => s.root))
  scene.add(root)
  // Paper and lettering. They are never drawn, but as long as they are here nobody has to build their shaders again.
  const flat = new PlaneGeometry()
  const samples = new Group().add(new Mesh(flat, new MeshBasicMaterial()), new Mesh(flat, new MeshBasicMaterial({ map, transparent: true, depthWrite: false })))
  let time = 0
  function empty(root: Group) {
    for (const c of [...root.children] as Mesh<BufferGeometry, Material & { map?: { dispose(): void } }>[]) {
      c.geometry.dispose()
      c.material.map?.dispose()
      c.material.dispose()
      c.removeFromParent()
    }
  }
  return {
    root,
    samples,
    say(n: number, line: string, style: Balloon | null, color: Color) {
      const s = slots[n]!
      s.live = !!line && !!style
      if (!line || !style) return
      empty(s.root)
      const lean = n ? 1 : -1
      const { w, h } = createBalloon(s.root, line, style, color, lean)
      Object.assign(s, { w: w * SIZE, h: h * SIZE, grow: 0, v: 0, turn: -lean * 0.5, vt: 0, x: NaN, shake: style.move === 'shake' ? 1 : 0 })
    },
    /** A hit makes the balloon swing. */
    knock(n: number, power: number) { slots[n]!.vt += (n ? -1 : 1) * power * 9; slots[n]!.vy += power * 2 },
    tick(dt: number, heads: Vector3[], top: number, half: number, still: boolean) {
      time += dt
      slots.forEach((s, n) => {
        const goal = s.live ? 1 : 0
        const k = Math.min(dt, 0.033)
        if (still) s.grow = goal
        else {
          s.v += ((goal - s.grow) * (s.live ? 330 : 500) - s.v * (s.live ? 17 : 40)) * k
          s.grow += s.v * k
        }
        s.root.visible = s.grow > 0.02
        if (!s.root.visible) return
        const head = heads[n]!
        const side = n ? -1 : 1
        const x = Math.max(-half + s.w / 2 + 0.12, Math.min(half - s.w / 2 - 0.12, head.x + side * s.w * 0.17))
        const y = Math.min(top - s.h / 2 - 0.08, Math.max(1.2, head.y) + 0.93 + s.h / 2)
        if (Number.isNaN(s.x) || still) Object.assign(s, { x, y, vx: 0, vy: 0, turn: still ? 0 : s.turn })
        s.vx += ((x - s.x) * 70 - s.vx * 11) * k
        s.vy += ((y - s.y) * 70 - s.vy * 11) * k
        s.x += s.vx * k
        s.y += s.vy * k
        s.vt += ((side * 0.045 - s.turn) * 120 - s.vt * 9) * k
        s.turn += s.vt * k
        const jolt = still ? 0 : s.shake * 0.012
        s.root.position.set(s.x + Math.sin(time * 61) * jolt, s.y + Math.sin(time * 47 + 1) * jolt, 0.62)
        s.root.rotation.set(0, side * 0.16 + s.vx * 0.05, s.turn + Math.sin(time * 53) * jolt)
        s.root.scale.setScalar(Math.max(0.01, s.grow) * SIZE)
      })
    },
    drop() { for (const s of slots) empty(s.root) },
  }
}
