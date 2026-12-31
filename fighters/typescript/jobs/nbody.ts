import { Dice } from './kit.ts'

const SUN = 4 * Math.PI * Math.PI
const body = (x: number, z: number, vy: number, mass: number) => ({ x, y: 0, z, vx: 0, vy, vz: 0, mass })

export const nbody = (seed: number, steps: number) => {
  const dice = new Dice(seed)
  const bodies = [body(0, 0, 0, SUN)]
  for (let i = 1; i < 5; i++) {
    const far = 3 * i + (dice.roll() >>> 24) / 256
    bodies.push(body(far, far / 16, Math.sqrt(SUN / far), SUN / (1000 * i)))
  }
  for (let step = 0; step < steps; step++) {
    for (let i = 0; i < bodies.length; i++) {
      const a = bodies[i]
      for (let j = i + 1; j < bodies.length; j++) {
        const b = bodies[j]
        const x = a.x - b.x
        const y = a.y - b.y
        const z = a.z - b.z
        const near = x * x + y * y + z * z
        const pull = 0.01 / (near * Math.sqrt(near))
        a.vx -= x * b.mass * pull
        a.vy -= y * b.mass * pull
        a.vz -= z * b.mass * pull
        b.vx += x * a.mass * pull
        b.vy += y * a.mass * pull
        b.vz += z * a.mass * pull
      }
    }
    for (const b of bodies) {
      b.x += b.vx * 0.01
      b.y += b.vy * 0.01
      b.z += b.vz * 0.01
    }
  }
  let energy = 0
  bodies.forEach((a, i) => {
    energy += a.mass * (a.vx * a.vx + a.vy * a.vy + a.vz * a.vz) / 2
    for (const b of bodies.slice(i + 1)) energy -= a.mass * b.mass / Math.hypot(a.x - b.x, a.y - b.y, a.z - b.z)
  })
  return Math.floor(Math.abs(energy) * 1e7 + 0.5)
}
