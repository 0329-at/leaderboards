import { AdditiveBlending, BoxGeometry, CircleGeometry, CylinderGeometry, Fog, Group, HemisphereLight, MeshBasicMaterial, Shape, ShapeGeometry, SphereGeometry } from 'three'
import { cel } from '../cel'
import { dice, gradient, paint } from '../paint'
import { banners } from '../shows'
import { backdrop, basic, circle, put, sheet } from './kit'
import type { RingSet } from './kit'

export function dojo(): RingSet {
  const [far, near] = [new Group(), new Group()]
  const roll = dice(21)
  backdrop(far, (c) => gradient(c, ['#4a1a52', '#a5305e', '#ee6650', '#ffb067', '#ffd99a']))
  put(far, new CircleGeometry(6, 56), basic('#ffe2a6', 1.7, { fog: false }), 0, 9.6, -68)
  put(far, new CircleGeometry(14, 56), basic('#ffb45c', 0.25, { fog: false, transparent: true, blending: AdditiveBlending }), 0, 9.6, -67)
  for (const [z, color, tall, seed] of [[-58, '#b4506a', 9, 1.3], [-46, '#7d2f5c', 6, 4.1], [-34, '#4c1c48', 3.6, 7.7]] as const) {
    const ridge = new Shape()
    ridge.moveTo(-60, -8)
    for (let x = -60; x <= 60; x += 1.5) ridge.lineTo(x, tall * (0.5 + 0.3 * Math.sin(x * 0.11 + seed) + 0.2 * Math.sin(x * 0.29 + seed * 2)))
    ridge.lineTo(60, -8)
    put(far, new ShapeGeometry(ridge), basic(color), 0, 0, z)
  }
  const red = cel({ color: '#c62f3c', shine: 0, rim: 0 })
  const roof = cel({ color: '#3a1030', shine: 0, rim: 0 })
  for (const x of [-3.4, 3.4]) put(far, new CylinderGeometry(0.3, 0.38, 7, 20), red, x, 2.4, -17)
  put(far, new BoxGeometry(8.4, 0.42, 0.4), red, 0, 4.7, -17)
  put(far, new BoxGeometry(10, 0.5, 0.7), red, 0, 5.9, -17)
  put(far, new BoxGeometry(10.8, 0.26, 0.95), roof, 0, 6.26, -17)
  // Temple roofs, left and right.
  for (const x of [-11.5, 11.5]) for (const [y, w] of [[1.4, 7], [3.6, 5], [5.5, 3.2]] as const) {
    put(far, new CylinderGeometry(w * 0.32, w * 0.62, 0.9, 4, 1), roof, x, y + 0.9, -22).rotation.y = Math.PI / 4
    put(far, new BoxGeometry(w * 0.62, 1.5, w * 0.62), red, x, y, -22)
  }
  far.add(new HemisphereLight('#ffc08a', '#7a2a58', 1.45))
  // Sunlight through the gate.
  const shafts = [-5.6, -2.6, 0.6, 3.6].map((x, i) => {
    const s = sheet(1.5 + (i % 2), 8, '#ffb768', 0.07)
    s.position.set(x, 2.4, -3.6 - i * 0.2)
    s.rotation.z = -0.62
    near.add(s)
    return s
  })
  let shake = 0
  // Lit from inside, so no lamp in the room changes it.
  const paper = new MeshBasicMaterial({ map: paint(8, 128, (c) => {
    gradient(c, ['#e0602c', '#ffb45e', '#ffedb8', '#ffc873', '#ee7a3a'])
    c.fillStyle = 'rgb(170 50 20/.5)'
    for (let y = 6; y < 128; y += 12) c.fillRect(0, y, 8, 2)
  }) })
  const cap = new MeshBasicMaterial({ color: '#5a1a30' })
  const lanterns = [-6.4, -4.9, 4.9, 6.4].map((x, i) => {
    const string = new Group()
    string.position.set(x, 5.4, -5.2)
    put(string, new CylinderGeometry(0.012, 0.012, 2.2, 6), cap, 0, -1.1)
    put(string, new SphereGeometry(0.34, 24, 16), paper, 0, -2.5 - (i % 2) * 0.35).scale.y = 1.2
    put(string, new CylinderGeometry(0.16, 0.16, 0.07, 16), cap, 0, -2.1 - (i % 2) * 0.35)
    near.add(string)
    return string
  })
  return {
    far, near, fog: new Fog('#e8705a', 30, 120), edge: '#ff8a4c',
    // The sun goes down right behind the gate. The hall is already dark.
    light: {
      key: { color: '#ffdcb4', power: 110, at: [-4.6, 5.4, 6.2], wide: 0.84, soft: 0.6 }, sky: '#c06a9a', ground: '#6a2048', ambient: 0.32,
      pool: { color: '#ffb04a', power: 0.6, at: [0.5, 0.52], wide: 0.2, tall: 0.5, dark: 0.26, lamp: 210 }, edges: ['#ff9a3c', '#a24dff'], mist: 0.8,
      lamps: [{ color: '#ff8a3c', power: 9, at: [-5, 2.9, -3.4] }, { color: '#ff8a3c', power: 9, at: [5, 2.9, -3.4] }],
      beams: 0,
    },
    show: banners(), fans: 'cats',
    floor: {
      mirror: 0.18,
      map: paint(1024, 512, (c) => {
        for (let y = 0; y < 512; y += 32) {
          let x = -roll(0, 200)
          while (x < 1024) {
            const w = roll(180, 340)
            const v = roll(0, 26)
            c.fillStyle = `rgb(${104 + v} ${50 + v * 0.6} ${42 + v * 0.5})`
            c.fillRect(x, y, w - 2, 30)
            c.fillStyle = 'rgb(40 12 20/.14)'
            for (let k = 0; k < 4; k++) c.fillRect(x, y + roll(3, 27), w - 2, 1)
            x += w
          }
        }
        circle(c, 'rgb(255 190 120/.42)')
      }),
    },
    weather: { color: '#ffc0d4', n: 70, size: 0.09, fall: 0.42, drift: 0.7, lit: false },
    tick(time, dt, { lamps }) {
      shake = Math.max(0, shake - dt * 0.6)
      lanterns.forEach((l, i) => { l.rotation.z = Math.sin(time * 1.1 + i * 1.9) * 0.07 + Math.sin(time * 7 + i) * 0.42 * shake ** 2 })
      lamps.forEach((l, i) => { l.intensity = 9 + Math.sin(time * 5 + i * 3) * 1.5 })
      shafts.forEach((s, i) => { (s.material as MeshBasicMaterial).opacity = 0.75 + Math.sin(time * 0.5 + i * 1.7) * 0.25 })
    },
    react(power) { shake = Math.max(shake, power) },
  }
}
