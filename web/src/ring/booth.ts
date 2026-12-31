import { ACESFilmicToneMapping, Color, DoubleSide, Group, HemisphereLight, Mesh, MeshBasicMaterial, PCFShadowMap, PMREMGenerator, PerspectiveCamera, PlaneGeometry, Scene, SpotLight, WebGLRenderer } from 'three'
import type { Material, Object3D } from 'three'
import type { Fighter } from '../lib/types'
import type { Pose } from '../motion/clip'
import { beltParts, createBelt } from './belt'
import type { BeltSpec } from './belt'
import { createBody, readyMade } from './body'
import { once, scrap } from './keep'
import { puff } from './paint'
import type { Light } from './sets/kit'
import { breathe } from './slices'
import { createGilt, createStudio } from './studio'
import { STUFF } from './stuff'
import { BELT_VIEW, FIGHTER_VIEW } from './types'
import type { View } from './types'
import { createWarmer, shadows } from './warm'

/** Something from the booth. It draws itself into any canvas on the page. */
export interface Model {
  pose(p: Pose, dt: number): void
  /** -1 to 1: how far it turns. */
  turn(by: number): void
  draw(to: HTMLCanvasElement): void
  drop(): void
}
export interface Booth {
  fighter(f: Fighter, color: string, way?: 1 | -1): Model
  belt(spec: BeltSpec): Model
  stop(): void
}

const LIGHT = {
  key: { color: '#fff0dc', power: 210, at: [-3.4, 5.2, 6.4], wide: 0.5, soft: 0.7 }, sky: '#aab4ff', ground: '#5a3560', ambient: 0.9, edges: ['#ff6fb0', '#5cc0ff'],
} as const

/** Somebody to try the lamps on: a plain box with a square on it. */
const NOBODY = { id: '', name: '', logo: { tile: '#ffffff', ink: '#000000', path: 'M6 6H18V18H6Z' }, skin: { wears: [] } } as unknown as Fighter

/**
 * A photo studio for everything outside the ring. One renderer takes all the pictures, on nothing, so they fit any page.
 * It opens in small pieces, with everything built that fighters and belts have in common. After that a picture takes no time.
 */
export async function createBooth(): Promise<Booth> {
  const renderer = new WebGLRenderer({ alpha: true, antialias: true, preserveDrawingBuffer: true, powerPreference: 'high-performance' })
  renderer.debug.checkShaderErrors = import.meta.env.DEV
  renderer.setPixelRatio(1)
  renderer.setClearColor(0, 0)
  renderer.toneMapping = ACESFilmicToneMapping
  renderer.toneMappingExposure = 1.18
  renderer.shadowMap.enabled = true
  renderer.shadowMap.type = PCFShadowMap
  // Big enough for most, because changing the size later makes the page wait.
  let [wide, tall] = [1024, 896]
  renderer.setSize(wide, tall, false)

  const scene = new Scene()
  const camera = new PerspectiveCamera(20, 1, 1, 60)
  const key = new SpotLight(LIGHT.key.color, LIGHT.key.power, 30, LIGHT.key.wide, LIGHT.key.soft)
  key.position.set(...LIGHT.key.at)
  key.target.position.set(0, 0.8, 0)
  key.castShadow = true
  key.shadow.mapSize.set(1024, 1024)
  key.shadow.radius = 5
  key.shadow.bias = -0.0004
  key.shadow.normalBias = 0.02
  const rims = LIGHT.edges.map((color, n) => {
    const l = new SpotLight(color, 130, 16, 0.8, 0.8)
    l.position.set(n ? 3 : -3, 3, -3.2)
    l.target.position.set(0, 0.8, 0)
    scene.add(l, l.target)
    return l
  })
  scene.add(key, key.target, new HemisphereLight(LIGHT.sky, LIGHT.ground, LIGHT.ambient))
  const warm = createWarmer(renderer, camera, breathe)
  const maker = new PMREMGenerator(renderer)
  await breathe()
  const studio = await createStudio(maker, LIGHT as unknown as Light, warm)
  scene.environment = studio.texture
  await breathe()
  const gilt = await createGilt(maker, warm)
  scene.environmentIntensity = 0.9
  const dot = puff()

  function shoot(it: Object3D, view: View, to: HTMLCanvasElement) {
    const { width: w, height: h } = to
    const pen = to.getContext('2d')
    if (!pen || !w || !h) return
    if (w > wide || h > tall) {
      wide = Math.max(w, wide)
      tall = Math.max(h, tall)
      renderer.setSize(wide, tall, false)
    }
    // Straight on, with the plane at z = 0 filling the view exactly.
    const [cx, cy] = [(view.left + view.right) / 2, (view.top + view.bottom) / 2]
    const far = 10
    const [hw, hh] = [(view.right - view.left) / 2 / far, (view.top - view.bottom) / 2 / far]
    camera.position.set(cx, cy, far)
    camera.projectionMatrix.makePerspective(-hw, hw, hh, -hh, 1, 60)
    camera.projectionMatrixInverse.copy(camera.projectionMatrix).invert()
    scene.add(it)
    renderer.setViewport(0, 0, w, h)
    renderer.setScissor(0, 0, w, h)
    renderer.setScissorTest(true)
    renderer.render(scene, camera)
    scene.remove(it)
    pen.clearRect(0, 0, w, h)
    pen.drawImage(renderer.domElement, 0, tall - h, w, h, 0, 0, w, h)
  }
  const wipe = (root: Object3D) => root.traverse((o) => {
    if (!(o instanceof Mesh)) return
    scrap(o.geometry)
    for (const m of [o.material].flat() as (Material & { map?: { dispose(): void } | null })[]) {
      if (m.map && m.map !== (dot as unknown)) m.map.dispose()
      m.dispose()
    }
  })

  // One of everything stays here for good. While it does, its shaders do too.
  const samples = new Group()
  await readyMade(breathe)
  createBody(samples, 0, NOBODY, '#ffffff', dot).pose({}, 0)
  await breathe()
  await beltParts(breathe)
  samples.add(createBelt({ holder: NOBODY, rivals: [] }, gilt.texture))
  await breathe()
  for (const m of [STUFF.vinyl('#ffffff'), STUFF.cloth('#ffffff', { side: DoubleSide }), STUFF.cloth('#ffffff', { vertexColors: true }), new MeshBasicMaterial(), new MeshBasicMaterial({ map: dot, transparent: true, side: DoubleSide })]) {
    samples.add(new Mesh(once('sample', () => new PlaneGeometry()), m))
  }
  const shade = new Group().add(...shadows())
  await warm(shade, scene)
  await warm(samples, scene, { last: true })
  await breathe()
  shoot(samples, FIGHTER_VIEW, Object.assign(document.createElement('canvas'), { width: 8, height: 8 }))

  return {
    fighter(f, color, way = 1) {
      const root = new Group()
      const body = createBody(root, way < 0 ? 1 : 0, f, color, dot)
      body.place(0)
      body.pose({}, 0)
      body.settle()
      let time = Math.random() * 9
      return {
        pose(p, dt) {
          body.pose(p, 0)
          time += dt
          if (dt) body.tick(time, dt)
          else {
            body.tick(time, 0)
            body.settle()
          }
        },
        turn(by) { root.rotation.y = by * 0.5 },
        draw(to) {
          rims[0]!.color.set(LIGHT.edges[0]).lerp(new Color(color), 0.4)
          shoot(root, FIGHTER_VIEW, to)
        },
        drop() { body.drop() },
      }
    },
    belt(spec) {
      const root = new Group()
      const belt = createBelt(spec, gilt.texture)
      belt.rotation.x = 0.1
      root.add(belt)
      return {
        pose() {},
        turn(by) {
          belt.rotation.y = by * 0.3
          belt.rotation.x = 0.1 + Math.abs(by) * 0.05
        },
        draw(to) { shoot(root, BELT_VIEW, to) },
        drop() { wipe(root) },
      }
    },
    stop() {
      studio.dispose()
      gilt.dispose()
      dot.dispose()
      renderer.dispose()
      renderer.forceContextLoss()
    },
  }
}
