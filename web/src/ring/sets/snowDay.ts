import { AdditiveBlending, Color, ConeGeometry, CylinderGeometry, DirectionalLight, DoubleSide, Fog, Group, HemisphereLight, Matrix4, PlaneGeometry, ShaderMaterial } from 'three'
import type { Material } from 'three'
import { cel } from '../cel'
import { dice, gradient, paint } from '../paint'
import { iceStatues } from '../shows'
import { backdrop, basic, circle, copies, put, put4 } from './kit'
import type { RingSet } from './kit'

export function snowDay(): RingSet {
  const [far, near] = [new Group(), new Group()]
  const roll = dice(54)
  backdrop(far, (c) => {
    gradient(c, ['#040c1c', '#0a2140', '#134a68', '#2f8f90', '#9fe8cf'])
    c.fillStyle = '#fff'
    for (let i = 0; i < 120; i++) c.fillRect(roll(0, 1024), roll(0, 170), roll(0.5, 1.6), roll(0.5, 1.6))
  })
  const aurora = new ShaderMaterial({
    transparent: true, depthWrite: false, blending: AdditiveBlending, side: DoubleSide, uniforms: { t: { value: 0 } },
    vertexShader: 'varying vec2 v; uniform float t; void main(){ v=uv; vec3 p=position; p.y+=sin(p.x*.13+t*.4)*1.6+sin(p.x*.05-t*.2)*2.; gl_Position=projectionMatrix*modelViewMatrix*vec4(p,1.); }',
    fragmentShader: 'varying vec2 v; uniform float t; void main(){ float f=.55+.45*sin(v.x*46.+t*.9+sin(v.x*13.-t)*2.); float a=smoothstep(0.,.12,v.y)*pow(1.-v.y,1.6)*f; vec3 c=mix(vec3(.25,1.,.68),vec3(.55,.4,1.),v.y); gl_FragColor=vec4(c*a*.9,a); }',
  })
  for (const [y, z] of [[15, -64], [20, -66]] as const) put(far, new PlaneGeometry(100, 11, 60, 1), aurora, 0, y, z)
  const rock = cel({ color: '#3d7d92', flatShading: true, shine: 0, rim: 0 })
  const snow = cel({ color: '#f2fbff', flatShading: true, shine: 0, rim: 0 })
  for (const [x, tall, z] of [[-26, 15, -56], [-12, 20, -60], [5, 14, -54], [19, 19, -58], [32, 14, -55]] as const) {
    const turn = roll(0, 3)
    put(far, new ConeGeometry(tall * 0.72, tall, 7), rock, x, tall / 2 - 4, z).rotation.y = turn
    put(far, new ConeGeometry(tall * 0.28, tall * 0.39, 7), snow, x, tall * 0.806 - 4 + 0.05, z).rotation.y = turn
  }
  const trunks: Matrix4[] = []
  for (let i = 0; i < 70; i++) {
    const z = roll(-44, -13)
    const x = roll(-1, 1) * -z * 0.75
    // Leave the middle open for the view.
    const s = roll(0.8, 1.5) * (Math.abs(x) < 4 ? 0.6 : 1)
    trunks.push(put4(x, -1.2, z, s))
  }
  const layer = (r: number, h: number, y: number, m: Material) => copies(far, new ConeGeometry(r, h, 8).translate(0, y, 0), m, trunks)
  const pine = cel({ color: '#1d5a60', flatShading: true, shine: 0, rim: 0 })
  layer(1.15, 1.7, 1.2, pine)
  layer(0.9, 1.5, 2.1, pine)
  layer(0.62, 1.3, 2.95, pine)
  layer(0.36, 0.55, 3.36, snow)
  // Camp fires at both ends of the ice.
  const flames = [-5.1, 5.1].flatMap((x) => {
    const log = cel({ color: '#5b3a2a', shine: 0, rim: 0 })
    for (let i = 0; i < 4; i++) put(near, new CylinderGeometry(0.055, 0.065, 0.62, 8), log, x, 0.08, -3.4).rotation.set(0, i * 0.8, Math.PI / 2 - 0.12)
    return [['#ff5a1f', 0.21, 0.72], ['#ff9d2e', 0.15, 0.56], ['#ffe9a0', 0.08, 0.36]].map(([color, r, h], i) => put(near, new ConeGeometry(r as number, h as number, 14, 1).translate(0, (h as number) / 2, 0), basic(color as string, 1.1, { transparent: true, opacity: 0.75, blending: AdditiveBlending, depthWrite: false }), x, 0.08, -3.4 + i * 0.02))
  })
  const [GREEN, VIOLET] = [new Color('#5dffb4'), new Color('#9a7bff')]
  let gust = 0
  const sun = new DirectionalLight('#b8ffe8', 0.8)
  sun.position.set(-4, 7, 6)
  far.add(new HemisphereLight('#9fdcff', '#234c70', 1.1), sun)
  return {
    far, near, fog: new Fog('#2f7f90', 18, 100), edge: '#7dffcf',
    // Polar night. The northern lights do the back, a camp fire warms one side.
    light: {
      key: { color: '#f3f0ff', power: 110, at: [-2.4, 7.4, 6.4], wide: 0.88, soft: 0.7 }, sky: '#5a9ad8', ground: '#1f4a78', ambient: 0.4,
      pool: { color: '#59f0c0', power: 0.32, at: [0.5, 0.6], wide: 0.26, tall: 0.42, dark: 0.3, lamp: 120 }, edges: ['#ff7a2c', '#4dffcf'], mist: 0.7,
      lamps: [{ color: '#6dffc0', power: 9, at: [0, 4.6, -3.6] }, { color: '#ff7a2a', power: 9, at: [-5.1, 0.8, -2.2] }],
      beams: 0,
    },
    show: iceStatues(), fans: 'penguins',
    floor: {
      mirror: 0.26,
      map: paint(1024, 512, (c) => {
        gradient(c, ['#5f93b4', '#41739a', '#5286a8'])
        c.strokeStyle = 'rgb(255 255 255/.4)'
        for (let i = 0; i < 70; i++) {
          c.lineWidth = roll(0.6, 2.4)
          c.beginPath()
          let [x, y] = [roll(0, 1024), roll(0, 512)]
          c.moveTo(x, y)
          for (let k = 0; k < 4; k++) c.lineTo(x += roll(-60, 60), y += roll(-26, 26))
          c.stroke()
        }
        circle(c, 'rgb(18 92 112/.55)')
      }),
    },
    weather: { color: '#ffffff', n: 190, size: 0.075, fall: 0.75, drift: 0.35, lit: false },
    tick(time, dt, { lamps }) {
      gust = Math.max(0, gust - dt)
      aurora.uniforms.t!.value = time
      lamps[0]!.color.copy(GREEN).lerp(VIOLET, 0.5 + 0.5 * Math.sin(time * 0.45))
      lamps[1]!.intensity = 9 + Math.sin(time * 13) * 1.2 + Math.sin(time * 7.3) * 1.2
      flames.forEach((f, i) => {
        f.scale.set(1 + Math.sin(time * 9 + i) * 0.1, 1 + Math.sin(time * 12 + i * 1.7) * 0.2 - gust * 0.5, 1)
        f.rotation.z = Math.sin(time * 6 + i * 2.1) * 0.09 + gust * 0.7
      })
    },
    // The wind of a good punch nearly puts the fires out.
    react(power) { gust = Math.max(gust, power * 0.8) },
  }
}
