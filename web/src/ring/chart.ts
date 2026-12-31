import { Color, Mesh, MeshBasicMaterial, PlaneGeometry } from 'three'
import type { Scene } from 'three'
import { GLOW, GLYPHS, RADIUS, SPREAD, along, broken, outline, point, slice, territory } from '../lib/radar'
import type { RadarPicture } from '../lib/radar'
import type { Lens } from './lens'
import { paint } from './paint'
import type { Box } from './types'

/** Its picture is as big as the one on the page, 620 by 480, drawn this many times finer. */
const FINE = 2.4
const [WIDE, TALL] = [620, 480]
/** Behind the fighters and whatever they throw, in front of the crowd. */
const DEPTH = -1.45
const line = (list: string) => `M${list.replaceAll(' ', 'L')}`
const ring = (list: string) => new Path2D(`${line(list)}Z`)
const HEX = ring(outline(Array<number>(6).fill(1)))
const BEAM = SPREAD.map((s) => new Path2D(slice(-s, s)))
const BADGE = new Path2D('M0-17 14.700-8.500V8.500L0 17-14.700 8.500V-8.500Z')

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
  const css = (color: string, white: number) => `#${new Color(color).lerp(WHITE, white).getHexString()}`

  function draw({ shapes, colors, leads, now, turn, glow, axes }: RadarPicture) {
    const c = pen
    c.setTransform(FINE, 0, 0, FINE, WIDE * FINE / 2, TALL * FINE / 2)
    c.clearRect(-WIDE / 2, -TALL / 2, WIDE, TALL)
    c.lineJoin = c.lineCap = 'round'
    const tint = (who: string) => (who === 'p1' ? colors[0] : who === 'p2' ? colors[1] : null)

    c.strokeStyle = '#b9a8f5'
    c.globalAlpha = 0.75
    c.lineWidth = 7
    c.setLineDash([3, 15])
    c.beginPath()
    c.arc(0, 0, 172, 0, Math.PI * 2)
    c.stroke()
    c.setLineDash([])

    const core = c.createRadialGradient(0, 0, 0, 0, 0, RADIUS)
    core.addColorStop(0, '#4b3d80')
    core.addColorStop(0.6, '#241c42')
    core.addColorStop(1, '#120d1f')
    c.fillStyle = core
    c.globalAlpha = 0.8
    c.fill(HEX)
    c.strokeStyle = '#b5a7e6'
    c.globalAlpha = 0.24
    c.lineWidth = 1.2
    for (const r of [0.25, 0.5, 0.75]) c.stroke(ring(outline(axes.map(() => r))))
    c.stroke(new Path2D(axes.map((_, i) => `M0 0L${point(i, 1).join(' ')}`).join('')))

    if (glow > 0) {
      if (now !== null) lamp.lerp(new Color(tint(leads[now]!) ?? '#b7a9e6').lerp(WHITE, 0.35), 0.16)
      const light = c.createRadialGradient(0, 0, 0, 0, 0, RADIUS)
      const [r, g, b] = lamp.getHexString().match(/../g)!.map((v) => parseInt(v, 16)) as [number, number, number]
      light.addColorStop(0, `rgb(${r} ${g} ${b}/0)`)
      light.addColorStop(1, `rgb(${r} ${g} ${b}/.2)`)
      c.save()
      c.clip(HEX)
      c.rotate(turn * Math.PI / 180)
      c.fillStyle = light
      c.globalAlpha = glow
      for (const path of BEAM) c.fill(path)
      c.restore()
    }

    const sheen = c.createLinearGradient(-50, -RADIUS, 50, RADIUS)
    sheen.addColorStop(0, 'rgb(255 255 255/.85)')
    sheen.addColorStop(0.45, 'rgb(143 127 206/.5)')
    sheen.addColorStop(1, 'rgb(207 196 245/.75)')
    c.strokeStyle = sheen
    c.globalAlpha = 1
    c.lineWidth = 2.2
    c.stroke(HEX)
    leads.forEach((who, i) => {
      const color = tint(who)
      if (!color) return
      const rim = new Path2D(line(territory(i)))
      c.strokeStyle = color
      for (const [w, o] of GLOW.slice(1)) {
        c.lineWidth = w * 0.7
        c.globalAlpha = o
        c.stroke(rim)
      }
      c.strokeStyle = css(color, 0.3)
      c.lineWidth = 3
      c.globalAlpha = 1
      c.stroke(rim)
    })

    for (const n of shapes.map((_, i) => shapes.length - 1 - i)) {
      const own = colors[n]!
      const shape = ring(outline(shapes[n]!))
      const [r, g, b] = new Color(own).getHexString().match(/../g)!.map((v) => parseInt(v, 16)) as [number, number, number]
      const body = c.createRadialGradient(0, 0, 0, 0, 0, RADIUS)
      body.addColorStop(0, `rgb(${r} ${g} ${b}/.06)`)
      body.addColorStop(0.55, `rgb(${r} ${g} ${b}/.2)`)
      body.addColorStop(1, `rgb(${r} ${g} ${b}/.5)`)
      c.fillStyle = body
      c.fill(shape)
      c.strokeStyle = own
      for (const [w, o] of GLOW) {
        c.lineWidth = w
        c.globalAlpha = o
        c.stroke(shape)
      }
      const edge = c.createLinearGradient(-90, -RADIUS, 90, RADIUS)
      edge.addColorStop(0, css(own, 0.55))
      edge.addColorStop(0.5, own)
      edge.addColorStop(1, css(own, 0.55))
      c.strokeStyle = edge
      c.lineWidth = 3.2
      c.globalAlpha = 1
      c.stroke(shape)
      if (!glow || !shapes[n]!.some(Boolean)) continue
      const [x, y] = point(turn / 60, along(shapes[n]!, turn))
      const orb = c.createRadialGradient(x, y, 0, x, y, 26)
      orb.addColorStop(0, '#fff')
      orb.addColorStop(0.3, `rgb(${r} ${g} ${b}/.75)`)
      orb.addColorStop(1, `rgb(${r} ${g} ${b}/0)`)
      c.globalAlpha = glow
      c.fillStyle = orb
      c.beginPath()
      c.arc(x, y, 26, 0, Math.PI * 2)
      c.fill()
      c.fillStyle = '#fff'
      c.beginPath()
      c.arc(x, y, 7, 0, Math.PI * 2)
      c.fill()
      c.globalAlpha = 1
    }

    axes.forEach(({ id, label }, i) => {
      const [x, y] = point(i, 1.17)
      const side = i % 3 === 0 ? 0 : i < 3 ? 1 : -1
      const lit = now === i
      c.save()
      c.translate(x, y)
      c.save()
      if (lit) c.scale(1.3, 1.3)
      const own = tint(leads[i]!) ?? '#8d86a3'
      c.fillStyle = lit ? own : '#1c1630'
      c.fill(BADGE)
      c.strokeStyle = own
      c.lineWidth = 2.5
      c.stroke(BADGE)
      c.translate(-9, -9)
      c.scale(0.75, 0.75)
      c.strokeStyle = lit ? '#120e1d' : '#f3effc'
      c.lineWidth = 2.2
      c.stroke(new Path2D(GLYPHS[id] ?? 'M12 9A3 3 0 1 0 12 15 3 3 0 0 0 12 9'))
      c.restore()
      c.font = '800 19px "Saira Variable", Saira, sans-serif'
      c.textAlign = side ? (side > 0 ? 'left' : 'right') : 'center'
      c.fillStyle = '#fff'
      c.strokeStyle = '#120d1f'
      c.lineWidth = 6
      broken(label, side !== 0).forEach((line, l) => {
        const at = [side * 25, (side ? 6 : i ? 36 : -25) + l * 20] as const
        c.strokeText(line, ...at)
        c.fillText(line, ...at)
      })
      c.restore()
    })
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
