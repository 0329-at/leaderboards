import { BoxGeometry, InstancedMesh, Matrix4, Quaternion, Vector3 } from 'three'
import type { Texture } from 'three'

import { cel, pen } from './cel'

const [ACROSS, DEEP, SIZE] = [36, 18, 0.5]
const WAVES = 5
const UP = new Vector3(0, 1, 0)

/** A floor of loose tiles. Every blow sends a wave through them. */
export function createTiles(back: number) {
  const material = cel({
    shine: 0, rim: 0, floor: true,
    // Each tile shows its own part of one big picture.
    before(shader) {
      shader.vertexShader = shader.vertexShader.replace('#include <uv_vertex>', `#include <uv_vertex>
        #ifdef USE_MAP
          vec2 flat_ = vec2(instanceMatrix[3].x + position.x, instanceMatrix[3].z + position.z);
          vMapUv = vec2(flat_.x / ${(ACROSS * SIZE).toFixed(1)} + .5, 1. - (flat_.y - ${back.toFixed(2)}) / ${(DEEP * SIZE).toFixed(1)});
        #endif`)
    },
  })
  const mesh = new InstancedMesh(new BoxGeometry(SIZE - 0.006, 0.3, SIZE - 0.006).translate(0, -0.15, 0), material, ACROSS * DEEP)
  mesh.receiveShadow = true
  // It covers the lines behind it, and has none of its own: lines around every tile would be a cage.
  pen(mesh, 0.005)
  mesh.frustumCulled = false
  const homes = Array.from({ length: ACROSS * DEEP }, (_, i) => new Vector3(((i % ACROSS) - ACROSS / 2 + 0.5) * SIZE, 0, back + (Math.floor(i / ACROSS) + 0.5) * SIZE))
  const waves = Array.from({ length: WAVES }, () => ({ x: 0, z: 0, age: 9, power: 0 }))
  const m = new Matrix4()
  const p = new Vector3()
  const q = new Quaternion()
  const one = new Vector3(1, 1, 1)
  const axis = new Vector3()
  homes.forEach((h, i) => mesh.setMatrixAt(i, m.makeTranslation(h)))
  let next = 0
  let still = true

  return {
    mesh,
    dress(map: Texture) {
      Object.assign(material, { map, needsUpdate: true })
    },
    wave(x: number, z: number, power: number) {
      Object.assign(waves[next]!, { x, z, power, age: 0 })
      next = (next + 1) % WAVES
      still = false
    },
    tick(dt: number) {
      if (still) return
      for (const w of waves) w.age += dt
      still = waves.every((w) => w.age > 2)
      homes.forEach((h, i) => {
        p.copy(h)
        axis.set(0, 0, 0)
        for (const w of still ? [] : waves) {
          if (w.age > 2) continue
          const [dx, dz] = [h.x - w.x, h.z - w.z]
          const d = Math.hypot(dx, dz) || 1e-3
          const off = (d - w.age * 6.5) / 0.55
          const lift = w.power * 0.62 * Math.exp(-off * off - w.age * 1.9)
          p.y += lift
          // Tiles lean away from the middle of it.
          axis.x += (dz / d) * lift * off * 1.5
          axis.z -= (dx / d) * lift * off * 1.5
        }
        const lean = axis.length()
        q.setFromAxisAngle(lean ? axis.divideScalar(lean) : UP, lean)
        mesh.setMatrixAt(i, m.compose(p, q, one))
      })
      mesh.instanceMatrix.needsUpdate = true
    },
  }
}
