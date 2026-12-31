import { Group, Matrix4, Mesh, Quaternion, Vector3 } from 'three'
import type { Object3D } from 'three'
import { createArms } from './arms'
import type { Block } from './arms'

/**
 * Keeps fighters on the floor. The moves say how a body leans and how a leg swings, and know nothing about the ground.
 * Whoever stands gets both soles flat on it with the knees bent to fit. Whoever is lying, rolling or upside down touches it
 * with their lowest point, whatever that is: a corner, a glove, a boot or a horn.
 */
export interface Leg { upper: Group; lower: Group; boot: Object3D }
export interface Stand {
  /** Degrees around the feet and around the middle, forwards is positive. */
  lean: number
  rot: number
  /** How high the body is meant to be. Below 0 it crouches or lies. */
  high: number
  way: 1 | -1
  /** Where the hips point without the twist of a punch. */
  facing: number
}
export const SOLE = -0.13
const Y = new Vector3(0, 1, 0)
const Z = new Vector3(0, 0, 1)
const STILL = new Quaternion()

const ramp = (from: number, to: number, v: number) => { const t = Math.max(0, Math.min(1, (v - from) / (to - from))); return t * t * (3 - 2 * t) }
const wrap = (deg: number) => Math.abs(((deg % 360) + 540) % 360 - 180)

/** Evenly spread directions. The outermost point in each is all of a shape that can ever touch a floor. */
const WAYS = Array.from({ length: 90 }, (_, i) => {
  const y = 1 - (i + 0.5) / 45
  const r = Math.sqrt(1 - y * y)
  return new Vector3(Math.cos(i * 2.39996) * r, y, Math.sin(i * 2.39996) * r)
})
/** Gloves and boots are the same on everybody. */
const hulls = new Map<string, Vector3[]>()
/** The outermost points of everything inside `part`, in its own space. */
export function hull(part: Object3D): Vector3[] {
  const { pack } = part.userData as { pack?: string }
  const have = pack && hulls.get(pack)
  if (have) return have
  part.updateWorldMatrix(true, true)
  const home = part.matrixWorld.clone().invert()
  // Thousands of points, ninety times over: plain numbers are ten times as fast here as vectors.
  const lists: Float64Array[] = []
  part.traverse((o) => {
    if (!(o instanceof Mesh)) return
    const at = o.geometry.getAttribute('position')
    const [a, b, c, , d, e, f, , g, h, i, , p, q, r] = home.clone().multiply(o.matrixWorld).elements
    const list = new Float64Array(at.count * 3)
    for (let n = 0; n < at.count; n++) {
      const [x, y, z] = [at.getX(n), at.getY(n), at.getZ(n)]
      list[n * 3] = a! * x + d! * y + g! * z + p!
      list[n * 3 + 1] = b! * x + e! * y + h! * z + q!
      list[n * 3 + 2] = c! * x + f! * y + i! * z + r!
    }
    lists.push(list)
  })
  const found = new Map<string, Vector3>()
  if (lists.length) for (const { x, y, z } of WAYS) {
    let [best, far, of] = [0, -Infinity, lists[0]!]
    for (const list of lists) for (let i = 0; i < list.length; i += 3) {
      const d = list[i]! * x + list[i + 1]! * y + list[i + 2]! * z
      if (d > far) {
        far = d
        best = i
        of = list
      }
    }
    found.set(`${lists.indexOf(of)} ${best}`, new Vector3().fromArray(of, best))
  }
  const points = [...found.values()]
  if (pack) hulls.set(pack, points)
  return points
}

export interface Arm { upper: Group; lower: Group; fist: Object3D }
export function createStance(tilt: Group, spin: Group, turn: Group, rig: Group, core: Group, legs: Leg[], arms: Arm[], block: Block) {
  const measure = () => legs.map(({ upper, lower, boot }) => ({
    hip: upper.position.clone(), one: lower.position.length(), two: boot.position.length(),
    thigh: lower.position.clone().normalize(), shin: boot.position.clone().normalize(), knee: lower.position.clone(), ankle: boot.position.clone(),
  }))
  const usual = measure()
  const spots = hull(core)
  const soles = legs.map(({ boot }) => hull(boot))
  const fists = arms.map(({ fist }) => hull(fist))
  const clear = createArms(arms, fists.map((points) => {
    const middle = points.reduce((sum, p) => sum.add(p), new Vector3()).divideScalar(points.length)
    return { middle, r: points.reduce((sum, p) => sum + p.distanceTo(middle), 0) / points.length }
  }), block)
  const [chain, back, m] = [new Matrix4(), new Matrix4(), new Matrix4()]
  const probe = new Vector3()
  const rest = tilt.position.y
  const hips = (usual[0]!.hip.y + usual[1]!.hip.y) / 2

  /** From the rig to the place where the fighter stands. */
  function link(to: Matrix4, last: Group) {
    for (const g of [tilt, spin, turn, last]) g.updateMatrix()
    return to.copy(tilt.matrix).multiply(spin.matrix).multiply(turn.matrix).multiply(last.matrix)
  }

  return function stand({ lean, rot, high, way, facing }: Stand) {
    // Some poses have longer legs, and stand higher on them.
    const bones = measure()
    const taller = usual[0]!.knee.y + usual[0]!.ankle.y - bones[0]!.knee.y - bones[0]!.ankle.y
    const long = (bones[0]!.one + bones[0]!.two) / (usual[0]!.one + usual[0]!.two)
    // Some walk on from below the floor. That is not a crouch.
    const near = high < 0 ? 1 - ramp(0.5, 0.8, -high) : 1 - ramp(0, 0.1, high)
    const upright = (1 - ramp(66, 86, Math.abs(lean))) * (1 - ramp(28, 58, wrap(rot)))
    // Whoever stands bends at the hips: they stay as high as they were.
    const angle = -tilt.rotation.z - spin.rotation.z
    tilt.position.y = rest + taller + hips * (1 - Math.cos(angle)) * near * upright
    const stood = tilt.position.y
    // A deep lean takes a step, or the fighter would fall over.
    const step = Math.sign(angle) * Math.max(0, Math.abs(Math.sin(angle)) - 0.2) * hips * 0.8
    for (const { boot } of legs) boot.quaternion.identity()
    const size = tilt.scale
    link(chain, rig)

    // Where each foot would be if nobody leaned, and how much of it is standing there. A raised leg is a kick: leave it alone.
    let drop = 0
    const swung = legs.map(({ upper, lower }, i) => {
      const b = bones[i]!
      const foot = b.ankle.clone().applyQuaternion(lower.quaternion).add(b.knee).applyQuaternion(upper.quaternion).add(b.hip)
      const flat = b.knee.clone().add(b.ankle).add(b.hip)
      return { foot, flat: flat.y, up: Math.max(0, foot.y - flat.y) }
    })
    // One of them carries the weight.
    const least = Math.min(...swung.map((s) => s.up))
    const plans = swung.map(({ foot, flat, up }, i) => {
      const b = bones[i]!
      const lifted = up - least * near
      const hold = near * upright * (1 - ramp(0.12 * long, 0.27 * long, up))
      foot.y = flat + taller + lifted
      foot.x *= way
      foot.applyAxisAngle(Y, facing).multiply(size)
      foot.y -= Math.min(0, high)
      foot.x += step
      if (!hold) return { hold, foot }
      const hip = b.hip.clone().applyMatrix4(chain)
      const whole = (b.one + b.two) * size.y * 0.998
      const [dx, dz] = [foot.x - hip.x, foot.z - hip.z]
      const wide = Math.hypot(dx, dz)
      const most = whole * (0.94 - 0.5 * ramp(0.12, 0.5, Math.abs(Math.sin(angle))))
      // Too far away for the leg: the foot follows.
      if (wide > most) {
        foot.x = hip.x + dx / wide * most
        foot.z = hip.z + dz / wide * most
      }
      drop = Math.max(drop, hold * (hip.y - foot.y - Math.sqrt(whole ** 2 - Math.min(wide, most) ** 2)))
      return { hold, foot }
    })
    // The body only comes down until it touches the floor.
    link(m, core)
    for (const p of spots) drop = Math.min(drop, Math.max(0, probe.copy(p).applyMatrix4(m).y + high))
    tilt.position.y = stood - drop
    link(chain, rig)
    back.copy(chain).invert()

    plans.forEach(({ hold, foot }, i) => {
      if (!hold) return
      const { upper, lower, boot } = legs[i]!
      const b = bones[i]!
      const line = foot.applyMatrix4(back).sub(b.hip)
      const far = Math.min(line.length(), b.one + b.two - 1e-4)
      line.normalize()
      // Two sides of the triangle are bones. The knee points forwards.
      const along = (b.one ** 2 - b.two ** 2 + far ** 2) / (2 * far)
      const out = Math.sqrt(Math.max(0, b.one ** 2 - along ** 2))
      const front = new Vector3(1, 0, 0.12).addScaledVector(line, -line.x - 0.12 * line.z).normalize()
      const knee = line.clone().multiplyScalar(along).addScaledVector(front, out)
      const thigh = new Quaternion().setFromUnitVectors(b.thigh, knee.clone().normalize())
      const shin = line.multiplyScalar(far).sub(knee).applyQuaternion(thigh.clone().invert()).normalize()
      upper.quaternion.slerp(thigh, hold)
      lower.quaternion.slerp(new Quaternion().setFromUnitVectors(b.shin, shin), hold)
      // The sole stays flat, whatever the body above it does.
      const level = new Quaternion().setFromAxisAngle(Y, -turn.rotation.y)
        .multiply(new Quaternion().setFromAxisAngle(Z, angle))
        .multiply(new Quaternion().setFromAxisAngle(Y, facing))
      if (way < 0) level.set(level.x, -level.y, -level.z, level.w)
      boot.quaternion.slerpQuaternions(STILL, upper.quaternion.clone().multiply(lower.quaternion).invert().multiply(level), hold)
    })

    // Nothing sinks into the floor, and nobody lies above it.
    let lowest = Infinity
    for (const { upper, lower, boot } of legs) {
      for (const g of [upper, lower, boot]) g.updateMatrix()
      m.copy(chain).multiply(upper.matrix).multiply(lower.matrix).multiply(boot.matrix)
      for (const p of soles[legs.findIndex((l) => l.boot === boot)]!) lowest = Math.min(lowest, probe.copy(p).applyMatrix4(m).y)
    }
    const planted = Math.max(...plans.map((p) => p.hold))
    let palms = Infinity
    clear()
    arms.forEach(({ upper, lower, fist }, i) => {
      let hand = 0
      // Whoever stands keeps standing: a hand that reaches the floor bends away from it.
      for (let turns = 0; turns < 14; turns++) {
        for (const g of [upper, lower, fist]) g.updateMatrix()
        m.copy(chain).multiply(upper.matrix).multiply(lower.matrix).multiply(fist.matrix)
        const low = Math.min(...fists[i]!.map((p) => probe.copy(p).applyMatrix4(m).y))
        hand = low
        if (low + high >= 0 || planted < 0.5) break
        lower.rotation.z += i ? 0.12 : -0.12
      }
      palms = Math.min(palms, hand)
    })
    link(m, core)
    for (const p of spots) lowest = Math.min(lowest, probe.copy(p).applyMatrix4(m).y)
    // Hands carry the weight as far as the feet don't.
    lowest += Math.min(0, palms - lowest) * (1 - planted) + high
    const loose = near * (1 - planted)
    tilt.position.y -= lowest < 0 ? lowest * (high < 0 ? near : 1) : lowest * loose
    return lowest
  }
}
