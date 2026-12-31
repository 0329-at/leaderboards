import { CapsuleGeometry, CylinderGeometry, Group, Mesh, TorusGeometry } from 'three'
import type { BufferGeometry, Material } from 'three'
import { pen } from './cel'
import { sculpt, turned } from './shapes'

const put = (to: Group, g: BufferGeometry, m: Material, x = 0, y = 0, z = 0) => {
  const mesh = new Mesh(g, m)
  mesh.position.set(x, y, z)
  to.add(mesh)
  return mesh
}
/** Too small for an outline of its own. */
const thin = (...it: Parameters<typeof put>) => pen(put(...it), 0)
interface Look { leather: Material; dark: Material; pale: Material }

/** A boxing glove. The wrist is at 0 and the knuckles point up. `thumb` is the side the thumb is on. */
export function createGlove({ leather, dark, pale }: Look, thumb: 1 | -1) {
  const g = new Group()
  // Full at the knuckles, narrow at the wrist, and flatter on the palm.
  put(g, sculpt((p) => {
    const top = (p.y + 1) / 2
    const wide = 0.115 + 0.06 * Math.sin(Math.min(1, top * 1.15) * Math.PI * 0.62)
    p.x *= wide
    p.z *= p.z > 0 ? wide * 0.98 : wide * 0.76
    p.y = p.y * 0.17 + 0.17
    p.z += 0.022 * top
  }), leather)
  const finger = put(g, new CapsuleGeometry(0.052, 0.12, 8, 18), leather, thumb * 0.135, 0.135, 0.055)
  finger.rotation.z = thumb * 0.3
  finger.rotation.x = 0.16
  // The seam, the cuff and the lace.
  const seam = thin(g, new TorusGeometry(0.148, 0.006, 8, 40), dark, 0, 0.18, 0.02)
  seam.scale.set(1.08, 1.08, 1)
  seam.rotation.y = Math.PI / 2
  put(g, turned([[0.07, -0.075], [0.104, -0.07], [0.11, -0.03], [0.1, 0.03], [0.108, 0.05], [0.09, 0.07]]), pale)
  thin(g, new TorusGeometry(0.108, 0.013, 10, 32), dark, 0, -0.024, 0).rotation.x = Math.PI / 2
  thin(g, new TorusGeometry(0.1, 0.01, 10, 32), dark, 0, 0.052, 0).rotation.x = Math.PI / 2
  return g
}

/** A high-top boot. The ankle is at 0 and the toe points right. */
export function createBoot({ leather, dark, pale }: Look) {
  const g = new Group()
  const LOW = -0.13
  // The upper: tall at the heel, low and round at the toe.
  put(g, sculpt((p) => {
    const toe = (p.x + 1) / 2
    const ease = toe * toe * (3 - 2 * toe)
    p.z *= 0.082 + 0.018 * ease
    p.y = p.y > 0 ? p.y * (0.15 - 0.055 * ease) : p.y * 0.03
    p.x = p.x * 0.178 + 0.052
    p.y += LOW + 0.045
  }), leather)
  put(g, turned([[0.07, -0.08], [0.088, -0.05], [0.086, 0.02], [0.094, 0.06], [0.088, 0.085], [0.07, 0.085]]), leather)
  thin(g, new TorusGeometry(0.086, 0.017, 10, 30), dark, 0, 0.074, 0).rotation.x = Math.PI / 2
  // The sole, and a strip of colour in it.
  const sole = (r: number, y: number, m: Material, fat: number) => put(g, sculpt((p) => {
    const flat = Math.max(-1, Math.min(1, p.y * 3.2))
    const side = Math.hypot(p.x, p.z) || 1
    const edge = Math.min(1, side * 1.25) / side
    const toe = (p.x * edge + 1) / 2
    p.set(p.x * edge * (0.186 + r) + 0.054, y + flat * fat, p.z * edge * (0.09 + 0.018 * toe + r))
  }, 40), m)
  sole(0.006, LOW + 0.024, pale, 0.024)
  pen(sole(0.01, LOW + 0.03, dark, 0.006), 0)
  // Laces, up the front.
  for (let i = 0; i < 4; i++) {
    const lace = thin(g, new CapsuleGeometry(0.0085, 0.066 - i * 0.004, 4, 8), pale, 0.143 - i * 0.026, -0.008 + i * 0.021, 0)
    lace.rotation.x = Math.PI / 2
  }
  thin(g, new CylinderGeometry(0.012, 0.012, 0.05, 10), dark, -0.092, 0.05, 0).rotation.z = 0.1
  return g
}
