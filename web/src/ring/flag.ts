import { CylinderGeometry, DoubleSide, Group, Mesh, PlaneGeometry } from 'three'
import { STUFF } from './stuff'

const LONG = 0.62
const TALL = 0.4
const TOP = 1.2

/** A white flag for whoever gives up. It grows out of the glove that holds it, so it goes wherever the hand goes. */
export function createFlag() {
  const root = new Group()
  const pole = new Mesh(new CylinderGeometry(0.02, 0.024, TOP, 12), STUFF.rubber('#b99a6b'))
  pole.position.y = TOP / 2 + 0.05
  const cloth = new Mesh(new PlaneGeometry(LONG, TALL, 14, 4).translate(LONG / 2, 0, 0), STUFF.cloth('#f3efe6', { side: DoubleSide }))
  cloth.position.y = TOP - TALL / 2 + 0.02
  root.add(pole, cloth)
  for (const m of [pole, cloth]) m.castShadow = m.receiveShadow = true
  root.visible = false
  let up = false
  let grown = 0
  return {
    root,
    raise(yes: boolean) { up = yes },
    tick(time: number, dt: number) {
      grown = up ? Math.min(1, grown + dt * 4) : 0
      root.visible = grown > 0
      if (!grown) return
      root.scale.setScalar(grown * (1 + 0.25 * Math.sin(grown * Math.PI)))
      const spots = cloth.geometry.attributes.position!
      for (let i = 0; i < spots.count; i++) {
        const far = spots.getX(i) / LONG
        spots.setZ(i, 0.075 * far * Math.sin(far * 6.5 - time * 7))
      }
      spots.needsUpdate = true
      cloth.geometry.computeVertexNormals()
    },
  }
}
