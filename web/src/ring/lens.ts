import { PerspectiveCamera } from 'three'

/**
 * A side-on camera, the way fighting games do it.
 * The plane the fighters stand on always lines up with the page, pixel for pixel, so bubbles and numbers stay put.
 * Moving the eye slides everything behind and in front of that plane.
 */
export function createLens() {
  const camera = new PerspectiveCamera(20, 1, 1, 120)
  camera.layers.enable(1)
  let half = { w: 4, h: 2 }
  let middle = 2
  let far = 12
  return {
    camera,
    get half() { return half },
    get middle() { return middle },
    get distance() { return far },
    fit(w: number, h: number, centre: number) {
      half = { w: w / 2, h: h / 2 }
      middle = centre
      far = half.h / Math.tan((10 * Math.PI) / 180)
    },
    /** Puts the eye at x, and at y above the middle of the picture. `near_` below 1 is a close-up of the spot at cx, cy. */
    aim(x: number, y: number, near_ = 1, cx = 0, cy = 0) {
      const { near, far: end } = camera
      const s = near / far
      camera.position.set(x, middle + y, far)
      camera.projectionMatrix.makePerspective((cx - half.w * near_ - x) * s, (cx + half.w * near_ - x) * s, (cy + half.h * near_ - y) * s, (cy - half.h * near_ - y) * s, near, end)
      camera.projectionMatrixInverse.copy(camera.projectionMatrix).invert()
      camera.updateMatrixWorld()
    },
  }
}
export type Lens = ReturnType<typeof createLens>
