import { BackSide, Color, InstancedMesh, Mesh, MeshDepthMaterial, PlaneGeometry, Texture, WebGLRenderTarget } from 'three'
import type { Camera, Material, Object3D, Scene, WebGLRenderer } from 'three'
import { wait } from './slices'

/** One thing, many copies of it, and many copies in their own colours. Each of those is another shader. */
export function kinds(m: Material): Mesh[] {
  const flat = new PlaneGeometry()
  const painted = new InstancedMesh(flat, m, 1)
  painted.setColorAt(0, new Color())
  return [new Mesh(flat, m), new InstancedMesh(flat, m, 1), painted]
}
/** What three.js draws shadows with. It makes its own, but these have the same shaders. */
export const shadows = () => kinds(new MeshDepthMaterial({ side: BackSide }))

/**
 * Makes everything ready to be drawn: the shaders are built, and the pictures are on the graphics card.
 * A thing that was not warmed up is made ready in the middle of its first frame, and the page stands still for that long.
 */
export function createWarmer(renderer: WebGLRenderer, camera: Camera, pause: () => Promise<void> | void) {
  const picture = new WebGLRenderTarget(1, 1)
  const ready = new WeakMap<Material, Set<string>>()
  /**
   * `room` has the lamps that shine on it. `last` is for what goes straight on the canvas. `faded` is for solid things that
   * will be see-through for a moment. `tell` hears how far it is, from 0 to 1.
   */
  return async function warm(root: Object3D, room: Object3D, { last = false, faded = false, tell }: { last?: boolean; faded?: boolean; tell?: (done: number) => void } = {}) {
    const cold: Mesh[] = []
    const pictures = new Set<Texture>()
    root.traverse((o) => {
      for (const m of [(o as Mesh).material ?? []].flat()) {
        const kind = `${room.id} ${last} ${faded || m.transparent} ${'map' in m && !!m.map} ${o instanceof InstancedMesh ? !!o.instanceColor : ''}`
        const had = ready.get(m) ?? new Set()
        if (had.has(kind)) continue
        ready.set(m, had.add(kind))
        cold.push(o as Mesh)
        for (const v of Object.values(m)) if (v instanceof Texture && !v.isRenderTargetTexture) pictures.add(v)
      }
    })
    for (const [i, o] of cold.entries()) {
      await pause()
      const before = renderer.getRenderTarget()
      renderer.setRenderTarget(last ? null : picture)
      const solid = [o.material].flat().filter((m) => faded && !m.transparent)
      for (const m of solid) m.transparent = true
      renderer.compile(o, camera, room as Scene)
      for (const m of solid) m.transparent = false
      // It may be on stage right now, so it goes back to the shader that is ready.
      if (solid.length) renderer.compile(o, camera, room as Scene)
      renderer.setRenderTarget(before)
      tell?.(0.6 * (i + 1) / cold.length)
    }
    for (const p of pictures) {
      await pause()
      renderer.initTexture(p)
    }
    // The browser builds shaders next to the page, all at the same time. Asking for one too early would stop everything.
    for (const p of [...renderer.info.programs!] as (typeof renderer.info.programs & object)[number][]) {
      while (!(p as unknown as { isReady(): boolean }).isReady()) {
        await wait(10)
        await pause()
      }
      await pause()
      if (renderer.info.programs!.includes(p)) p.getUniforms()
    }
    tell?.(1)
  }
}
export type Warm = ReturnType<typeof createWarmer>
