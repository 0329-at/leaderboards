import { Quaternion, Vector3 } from 'three'
import type { Object3D } from 'three'
import type { Arm } from './stance'

/**
 * Keeps hands and elbows out of the body. Moves are drawn flat, so an arm that crosses the chest would go straight through it.
 * Here it goes around instead, by way of the front, and the shoulder stays where it is.
 */
export interface Block { at: Vector3; half: Vector3 }

const ELBOW = 0.07
const EDGE = 6
/** How far out a point is: below 1 it is inside the rounded box. */
const depth = (p: Vector3, a: number, b: number, c: number) => (Math.abs(p.x / a) ** EDGE + Math.abs(p.y / b) ** EDGE + Math.abs(p.z / c) ** EDGE) ** (1 / EDGE)

/** Moves a ball out of the box, forwards when it is deep inside. It starts from nothing, so an arm never jumps. */
export function outside(p: Vector3, r: number, { at, half }: Block): Vector3 {
  const q = p.clone().sub(at)
  const [a, b, c] = [half.x + r, half.y + r, half.z + r]
  const f = depth(q, a, b, c)
  if (f >= 1) return p.clone()
  q.z += (1 - f) * c * 1.6
  const g = depth(q, a, b, c)
  if (g < 1) q.multiplyScalar(1 / Math.max(g, 0.05))
  return q.add(at)
}

export function createArms(arms: Arm[], palms: { middle: Vector3; r: number }[], block: Block) {
  const turn = new Quaternion()
  return function clear() {
    arms.forEach(({ upper, lower, fist }: Arm & { fist: Object3D }, i) => {
      const { middle, r } = palms[i]!
      const hand = middle.clone().multiply(fist.scale).applyQuaternion(fist.quaternion).add(fist.position)
      const from = upper.position
      const elbow = lower.position.clone().applyQuaternion(upper.quaternion)
      const reach = hand.clone().applyQuaternion(lower.quaternion).applyQuaternion(upper.quaternion).add(elbow)
      const [one, two] = [elbow.length(), hand.length()]
      const goal = outside(reach.clone().add(from), r * fist.scale.x, block).sub(from)
      const bend = outside(elbow.clone().add(from), ELBOW, block).sub(from)
      if (goal.distanceTo(reach) < 1e-4 && bend.distanceTo(elbow) < 1e-4) return
      const line = goal.clone().normalize()
      const far = Math.max(Math.abs(one - two) + 1e-3, Math.min(goal.length(), one + two - 1e-3))
      const along = (one ** 2 - two ** 2 + far ** 2) / (2 * far)
      const side = bend.addScaledVector(line, -bend.dot(line))
      if (side.lengthSq() < 1e-6) side.set(0, 0, 1).addScaledVector(line, -line.z)
      const joint = line.clone().multiplyScalar(along).addScaledVector(side.normalize(), Math.sqrt(Math.max(0, one ** 2 - along ** 2)))
      upper.quaternion.premultiply(turn.setFromUnitVectors(elbow.normalize(), joint.clone().normalize()))
      const wrist = line.multiplyScalar(far).sub(joint).applyQuaternion(upper.quaternion.clone().invert()).normalize()
      lower.quaternion.premultiply(turn.setFromUnitVectors(hand.applyQuaternion(lower.quaternion).normalize(), wrist))
    })
  }
}
