import { BackSide, BoxGeometry, Color, DoubleSide, Mesh, MeshBasicMaterial, PlaneGeometry, Scene, ShaderMaterial } from 'three'
import type { PMREMGenerator } from 'three'
import type { Light } from './sets/kit'
import type { Warm } from './warm'

/** Turns a room into something to reflect. Every renderer has one `maker` and keeps it, because it needs shaders of its own. */
async function shine(maker: PMREMGenerator, room: Scene, blur: number, warm: Warm) {
  await warm(room, room)
  const target = maker.fromScene(room, blur)
  room.traverse((o) => {
    if (!(o instanceof Mesh)) return
    o.geometry.dispose()
    o.material.dispose()
  })
  return target
}

/** What smooth things reflect in a place: its main lamp as a big soft window, its two coloured lights as tall strips, and a ceiling that fades into the dark. */
export function createStudio(maker: PMREMGenerator, light: Light, warm: Warm) {
  const room = new Scene()
  const dome = new Mesh(new BoxGeometry(24, 14, 24), new ShaderMaterial({
    side: BackSide, uniforms: { top: { value: new Color(light.sky).lerp(new Color('#fff'), 0.45).multiplyScalar(0.6) }, low: { value: new Color(light.ground).multiplyScalar(0.3) } },
    vertexShader: 'varying float h; void main(){ h=position.y/7.; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.); }',
    fragmentShader: 'varying float h; uniform vec3 top,low; void main(){ gl_FragColor=vec4(mix(mix(low,vec3(.012,.01,.024),smoothstep(-1.,-.1,h)),top,smoothstep(-.1,1.,h)),1.); }',
  }))
  room.add(dome)
  const [x, y, z] = light.key.at
  const boxes: [string, number, [number, number, number], number, number][] = [[light.key.color, 6, [x * 1.1, y, z * 0.8], 5, 2.6], [light.edges[0], 7, [-8, 2, -1], 1.6, 7], [light.edges[1], 7, [8, 2, -1], 1.6, 7]]
  for (const [color, power, at, w, h] of boxes) {
    const m = new Mesh(new PlaneGeometry(w, h), new MeshBasicMaterial({ color: new Color(color).multiplyScalar(power), side: DoubleSide }))
    m.position.set(...at)
    m.lookAt(0, 0, 0)
    room.add(m)
  }
  return shine(maker, room, 0.02, warm)
}

/** What gold wants to see: big soft windows with dark between them. Without the dark it looks like yellow plastic. */
export function createGilt(maker: PMREMGenerator, warm: Warm) {
  const room = new Scene()
  room.add(new Mesh(new BoxGeometry(24, 14, 24), new MeshBasicMaterial({ color: new Color('#5a3d2a').multiplyScalar(0.7), side: BackSide })))
  for (const [color, power, at, w, h] of [['#fff6e4', 5, [0, 6, 5], 9, 2.6], ['#ffe2b0', 3, [0, -5, 6], 10, 1.6], ['#ffffff', 5, [-7, 1, 4], 1.4, 6], ['#ffd9c0', 4, [7, 2, 4], 1.4, 6], ['#fff0d0', 1.6, [0, 0.6, 9], 5, 2]] as [string, number, [number, number, number], number, number][]) {
    const m = new Mesh(new PlaneGeometry(w, h), new MeshBasicMaterial({ color: new Color(color).multiplyScalar(power), side: DoubleSide }))
    m.position.set(...at)
    m.lookAt(0, 0, 0)
    room.add(m)
  }
  return shine(maker, room, 0.015, warm)
}
