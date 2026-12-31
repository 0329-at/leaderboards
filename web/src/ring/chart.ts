import { Color, Mesh, MeshBasicMaterial, PlaneGeometry } from 'three'
import type { Scene } from 'three'
import { TALL, WIDE, paintRadar } from '../lib/chart'
import type { RadarPicture } from '../lib/radar'
import type { Lens } from './lens'
import { paint } from './paint'
import type { Box } from './types'

/** Its picture is as big as the one on the page, drawn this many times finer. */
const FINE = 2.4
/** Behind the fighters and whatever they throw, in front of the crowd. */
const DEPTH = -1.45

/** The six stats as a board that stands on the stage, so a fight goes on in front of it. */
export function createChart(scene: Scene) {
  let pen!: CanvasRenderingContext2D
  const map = paint(WIDE * FINE, TALL * FINE, (c) => { pen = c })
  map.anisotropy = 4
  const board = new Mesh(new PlaneGeometry(1, 1), new MeshBasicMaterial({ map, transparent: true, opacity: 0, depthWrite: false, fog: false }))
  board.position.z = DEPTH
  board.renderOrder = -1
  // Only the main camera sees it. The wet floor and the billboard do not.
  board.layers.set(1)
  board.visible = false
  scene.add(board)
  let up = 0
  let on = false
  /** Some pages keep the chart to themselves. */
  let room = false
  let stale: RadarPicture | null = null
  /** The light changes colour on its way to the next stat. */
  const lamp = new Color('#b7a9e6')
  const WHITE = new Color('#fff')

  function draw(picture: RadarPicture) {
    const { colors, leads, now, glow } = picture
    if (glow > 0 && now !== null) {
      const who = { p1: colors[0], p2: colors[1] }[leads[now]!]
      lamp.lerp(new Color(who ?? '#b7a9e6').lerp(WHITE, 0.35), 0.16)
    }
    pen.setTransform(FINE, 0, 0, FINE, WIDE * FINE / 2, TALL * FINE / 2)
    pen.clearRect(-WIDE / 2, -TALL / 2, WIDE, TALL)
    paintRadar(pen, picture, { lamp: `#${lamp.getHexString()}` })
    map.needsUpdate = true
  }

  return {
    /** Where the chart sits on the page, in units of the stage. From there it is moved back without looking smaller. */
    place(box: Box | null, lens: Lens) {
      room = !!box
      if (!box) return
      const { x, y, width, height: tall } = box
      const back = (lens.distance - DEPTH) / lens.distance
      const eye = lens.middle + 0.55
      // The page fits the whole picture into its box, so the tighter side decides.
      const size = Math.min(width / WIDE, tall / TALL) * back
      // It hangs from where the page has its top, and stops short of the floor.
      const top = eye + (y - eye) * back + size * TALL / 2
      const height = Math.min(size * TALL, top - 0.04)
      board.scale.set(height * WIDE / TALL, height, 1)
      board.position.set(x * back, top - height / 2, DEPTH)
    },
    show(picture: RadarPicture) { stale = picture },
    raise(yes: boolean) { on = yes },
    tick(real: number, away: number, still: boolean) {
      up = still ? Number(on) : Math.max(0, Math.min(1, up + (on ? real : -real) / 0.35))
      board.visible = room && up > 0 && away < 1
      if (!board.visible) return
      board.material.opacity = up * (1 - away)
      if (stale) draw(stale)
      stale = null
    },
    drop() { map.dispose() },
  }
}
