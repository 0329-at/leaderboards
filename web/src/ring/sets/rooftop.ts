import { AdditiveBlending, BoxGeometry, CircleGeometry, ConeGeometry, CylinderGeometry, Fog, Group, HemisphereLight, PlaneGeometry } from 'three'
import { cel } from '../cel'
import { dice, gradient, paint } from '../paint'
import { billboard } from '../shows'
import { backdrop, basic, circle, copies, put, put4, sheet } from './kit'
import type { RingSet } from './kit'

export function rooftop(): RingSet {
  const [far, near] = [new Group(), new Group()]
  const roll = dice(7)
  backdrop(far, (c) => {
    gradient(c, ['#0a0820', '#1c1450', '#4c2a8c', '#b04fa8', '#ff9a86'])
    c.fillStyle = '#fff'
    for (let i = 0; i < 160; i++) c.fillRect(roll(0, 1024), roll(0, 190), roll(0.5, 1.8), roll(0.5, 1.8))
  })
  const moon = put(far, new CircleGeometry(3.4, 48), basic('#ffe9cf', 1.5, { fog: false }), 15, 19, -66)
  put(far, new CircleGeometry(6.6, 48), basic('#ffcfa8', 0.16, { fog: false, transparent: true, blending: AdditiveBlending }), moon.position.x, 19, -65)
  // Three rows of towers. The nearer, the darker.
  for (const [z, wall, n, low, high] of [[-52, '#4a3590', 26, 5, 15], [-36, '#2a1d5e', 20, 3, 11], [-24, '#160f38', 14, 1, 7]] as const) {
    const glass = paint(128, 256, (c) => {
      c.fillStyle = wall
      c.fillRect(0, 0, 128, 256)
      for (let y = 8; y < 250; y += 14) for (let x = 8; x < 120; x += 14) {
        const v = roll()
        c.fillStyle = v < 0.2 ? '#ffd48a' : v < 0.27 ? '#8fd4ff' : v < 0.31 ? '#ff8fd0' : 'rgb(0 0 0/.16)'
        c.fillRect(x, y, 7, 8)
      }
    })
    const spread = -z * 0.95
    copies(far, new BoxGeometry(1, 1, 1), basic('#ffffff', 1.25, { map: glass }), Array.from({ length: n }, (_, i) => {
      const tall = roll(low, high) * (0.8 + Math.abs(i / n - 0.5) * 0.9)
      return put4((i / (n - 1) - 0.5) * spread * 1.7 + roll(-1, 1), tall / 2 - 3, z + roll(-3, 3), roll(1.6, 3.4) * (-z / 34), tall, 2)
    }))
  }
  const searchlights = [-13, 6].map((x) => {
    const s = sheet(5, 46, '#b9a8ff', 0.5)
    s.geometry.rotateZ(Math.PI).translate(0, 23, 0)
    s.position.set(x, -4, -40)
    far.add(s)
    return s
  })
  // Neon for people who read code.
  const glyphs = ([['{ }', 4.4, 4.3, '#ff5cb0', 2.3], [';', 6.3, 3.2, '#5ce1ff', 2], ['=>', 3.1, 2.7, '#ffd257', 1.5]] as const).map(([text, x, y, color, size]) => {
    const map = paint(256, 256, (c) => {
      c.font = '700 150px "Chakra Petch", monospace'
      c.textAlign = 'center'
      c.textBaseline = 'middle'
      c.lineJoin = 'round'
      c.shadowColor = '#fff'
      c.shadowBlur = 22
      c.strokeStyle = '#fff'
      c.lineWidth = 7
      for (let i = 0; i < 2; i++) c.strokeText(text, 128, 132)
    })
    return put(far, new PlaneGeometry(size, size), basic(color, 2.6, { map, transparent: true, blending: AdditiveBlending, depthWrite: false, fog: false }), x, y, -12.4)
  })
  let dark = 0
  const signs = ([[-9, 5.4, '#ff4fa3', 2.6, 0.5], [-9, 4.6, '#4fd8ff', 1.7, 0.3], [10.5, 4.6, '#b58cff', 0.5, 2.8], [4.5, 2.6, '#ffc648', 1.5, 0.3]] as const)
    .map(([x, y, color, w, h]) => put(far, new BoxGeometry(w, h, 0.1), basic(color, 2.4), x, y, -21))
  // A water tower and a chimney share the roof with the fighters.
  const wood = cel({ color: '#4b3a66', shine: 0, rim: 0 })
  put(far, new CylinderGeometry(1, 1, 1.8, 16), wood, -7.2, 3, -13)
  put(far, new ConeGeometry(1.25, 0.8, 16), wood, -7.2, 4.3, -13)
  for (const x of [-7.9, -6.5]) put(far, new BoxGeometry(0.12, 3, 0.12), wood, x, 0.8, -13)
  put(far, new BoxGeometry(1.3, 3, 1.3), wood, 7.4, 0.6, -12)
  far.add(new HemisphereLight('#8f7bff', '#ff8fb0', 1.6))
  return {
    far, near, fog: new Fog('#7a3f9e', 24, 105), edge: '#a970ff',
    // Night. The city glows behind them, pink neon on the left and blue on the right.
    light: {
      key: { color: '#ffeee2', power: 104, at: [-3, 6.6, 6.6], wide: 0.84, soft: 0.6 }, sky: '#7a74ff', ground: '#7a2a86', ambient: 0.34,
      pool: { color: '#ff7fb4', power: 0.34, at: [0.5, 0.5], wide: 0.24, tall: 0.42, dark: 0.3, lamp: 120 }, edges: ['#ff2f9a', '#25b8ff'], mist: 0.5,
      lamps: [{ color: '#ff2f9a', power: 3, at: [-5.6, 1.7, -0.6] }, { color: '#22b4ff', power: 3, at: [5.6, 1.7, -0.6] }],
      beams: 0.1,
    },
    show: billboard(), fans: 'people',
    floor: {
      mirror: 0.3,
      map: paint(1024, 512, (c) => {
        c.fillStyle = '#251c48'
        c.fillRect(0, 0, 1024, 512)
        for (let x = 0; x < 1024; x += 64) for (let y = 0; y < 512; y += 64) {
          c.fillStyle = `rgb(${roll(30, 46)} ${roll(24, 34)} ${roll(68, 92)})`
          c.fillRect(x + 1.5, y + 1.5, 61, 61)
        }
        circle(c, 'rgb(190 150 255/.5)')
      }),
    },
    weather: { color: '#ffb98a', n: 60, size: 0.05, fall: -0.18, drift: 0.2, lit: true },
    tick(time, dt, { lamps }) {
      dark = Math.max(0, dark - dt * 1.6)
      const on = (i: number) => Math.sin(time * (i + 2) * 1.3) + Math.sin(time * 11 + i * 5) > -1.75 && !(dark > 0.15 && Math.sin(time * 70 + i * 2) > 0.1)
      ;[...signs, ...glyphs].forEach((s, i) => { s.visible = on(i) })
      lamps.forEach((l, i) => { l.intensity = 3 * (on(i + 4) ? 1 : 0.15) })
      searchlights.forEach((s, i) => { s.rotation.z = Math.sin(time * 0.31 + i * 2.4) * 0.5 })
    },
    // A big hit and half the block loses power.
    react(power) { dark = Math.max(dark, power) },
  }
}
