import { AdditiveBlending, BoxGeometry, Color, CylinderGeometry, Fog, Group, HemisphereLight, Matrix4, MeshBasicMaterial, PlaneGeometry, TorusGeometry } from 'three'
import { cel } from '../cel'
import { dice, gradient, paint } from '../paint'
import { holograms } from '../shows'
import { backdrop, basic, circle, copies, put, put4 } from './kit'
import type { RingSet } from './kit'

export function dataCenter(): RingSet {
  const [far, near] = [new Group(), new Group()]
  const roll = dice(33)
  backdrop(far, (c) => gradient(c, ['#04101f', '#0a2747', '#12538a', '#1c7cbc', '#0c2c4c']))
  const steel = cel({ color: '#1b3350', shine: 0, rim: 0 })
  const racks: Matrix4[] = []
  const lights: Matrix4[] = []
  for (const side of [-1, 1]) for (let i = 0; i < 9; i++) {
    const [x, z] = [side * (6.8 + i * 0.12), -9 - i * 4.4]
    racks.push(put4(x + side * 1.4, 3.2, z, 2.8, 9.4, 3.7))
    for (let y = -1; y < 7.6; y += 0.42) for (let k = 0; k < 7; k++) {
      if (roll() < 0.55) lights.push(put4(x - side * 0.02, y, z - 1.5 + k * 0.48, 0.03, 0.1, 0.26))
    }
  }
  copies(far, new BoxGeometry(1, 1, 1), steel, racks)
  const leds = copies(far, new BoxGeometry(1, 1, 1), new MeshBasicMaterial(), lights)
  const LED = ['#53ffb0', '#53ffb0', '#4fc3ff', '#4fc3ff', '#ffb84d', '#0c2238'].map((c) => new Color(c).multiplyScalar(1.7))
  lights.forEach((_, i) => leds.setColorAt(i, LED[Math.floor(roll(0, LED.length))]!))
  // The core at the end of the aisle.
  put(far, new CylinderGeometry(1.5, 1.5, 22, 32), basic('#59c8ff', 1.5), 0, 6, -48)
  put(far, new CylinderGeometry(2.6, 2.6, 22, 32), basic('#59c8ff', 0.3, { transparent: true, blending: AdditiveBlending }), 0, 6, -48)
  const rings = [0, 1, 2, 3].map((i) => {
    const ring = put(far, new TorusGeometry(3.6 + i * 0.5, 0.12, 10, 60), basic(i % 2 ? '#7dffcf' : '#9fe0ff', 1.8), 0, 1 + i * 3.4, -46)
    ring.rotation.x = Math.PI / 2
    return ring
  })
  // The scanner: a sheet of light that walks through the fighters.
  const scan = put(near, new PlaneGeometry(0.03, 4.6), basic('#5af0ff', 1.6, { transparent: true, opacity: 0.55, blending: AdditiveBlending, depthWrite: false }), 0, 2.3, -1.2)
  const wash = put(near, new PlaneGeometry(0.05, 7.4), basic('#5af0ff', 1.8, { transparent: true, blending: AdditiveBlending, depthWrite: false }), 0, 0.008, -1)
  wash.rotation.x = -Math.PI / 2
  let alarm = 0
  const RED = new Color('#ff2a2a').multiplyScalar(2)
  const pipe = cel({ color: '#2b5a86', shine: 0, rim: 0 })
  for (const x of [-4.4, -3.6, 3.6, 4.4]) put(far, new CylinderGeometry(0.16, 0.16, 46, 10), pipe, x, 8, -28).rotation.x = Math.PI / 2
  far.add(new HemisphereLight('#cfe6ff', '#1c4a78', 2.4))
  return {
    far, near, fog: new Fog('#0f4a7c', 20, 80), edge: '#4fc3ff',
    // Dark aisles, one bright core at the end, and a scanner that never stops.
    light: {
      key: { color: '#eef6ff', power: 128, at: [2.2, 7.6, 5.6], wide: 0.8, soft: 0.55 }, sky: '#3d86d8', ground: '#0a2f58', ambient: 0.3,
      pool: { color: '#3fb4ff', power: 0.42, at: [0.5, 0.55], wide: 0.17, tall: 0.55, dark: 0.3, lamp: 150 }, edges: ['#18e0ff', '#5a5cff'], mist: 0.45,
      lamps: [{ color: '#37e0ff', power: 1.4, at: [0, 1, 1.2] }, { color: '#ff2a2a', power: 0, at: [0, 3.4, 3] }],
      beams: 0,
    },
    show: holograms(), fans: 'ducks',
    floor: {
      mirror: 0.42,
      map: paint(1024, 512, (c) => {
        c.fillStyle = '#0d1c30'
        c.fillRect(0, 0, 1024, 512)
        c.strokeStyle = '#2f7fb8'
        c.lineWidth = 2
        c.beginPath()
        for (let x = 0; x <= 1024; x += 64) { c.moveTo(x, 0); c.lineTo(x, 512) }
        for (let y = 0; y <= 512; y += 64) { c.moveTo(0, y); c.lineTo(1024, y) }
        c.stroke()
        circle(c, 'rgb(125 220 255/.75)')
      }),
    },
    weather: { color: '#7dd8ff', n: 70, size: 0.045, fall: -0.45, drift: 0.05, lit: true },
    tick(time, dt, { lamps }) {
      alarm = Math.max(0, alarm - dt * 1.3)
      const x = Math.sin(time * 0.55) * 5.6
      scan.position.x = wash.position.x = lamps[0]!.position.x = x
      lamps[1]!.intensity = alarm > 0 ? 46 * alarm * (0.5 + 0.5 * Math.sin(time * 26)) : 0
      rings.forEach((r, i) => { r.position.y = 1 + ((i * 3.4 + time * 1.6) % 13.6) })
      // Every blow is somebody's incident. The lights go red, and then recover one by one.
      for (let k = 0; k < (alarm > 0.5 ? 60 : 22); k++) leds.setColorAt(Math.floor(Math.random() * lights.length), alarm > 0.5 ? RED : LED[Math.floor(Math.random() * LED.length)]!)
      leds.instanceColor!.needsUpdate = true
    },
    react(power) { alarm = Math.max(alarm, power * 1.3) },
  }
}
