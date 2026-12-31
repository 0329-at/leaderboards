import { CanvasTexture, RepeatWrapping, SRGBColorSpace } from 'three'

/** Every texture is drawn here, in code. There are no image files. */
export function paint(w: number, h: number, draw: (c: CanvasRenderingContext2D) => void, repeat?: [number, number]): CanvasTexture {
  const canvas = document.createElement('canvas')
  canvas.width = w
  canvas.height = h
  draw(canvas.getContext('2d')!)
  const map = new CanvasTexture(canvas)
  map.colorSpace = SRGBColorSpace
  map.anisotropy = 8
  if (repeat) {
    map.wrapS = map.wrapT = RepeatWrapping
    map.repeat.set(...repeat)
  }
  return map
}

export const rand = (a: number, b: number) => a + Math.random() * (b - a)
export const any = <T>(list: readonly T[]) => list[Math.floor(Math.random() * list.length)]!

/** The same scenery every visit. */
export function dice(seed: number) {
  let s = seed
  return (a = 0, b = 1) => {
    s = (s * 1664525 + 1013904223) % 4294967296
    return a + (s / 4294967296) * (b - a)
  }
}

export function gradient(c: CanvasRenderingContext2D, stops: string[]) {
  const g = c.createLinearGradient(0, 0, 0, c.canvas.height)
  stops.forEach((s, i) => g.addColorStop(i / (stops.length - 1), s))
  c.fillStyle = g
  c.fillRect(0, 0, c.canvas.width, c.canvas.height)
}

/** A soft round dot, for glows, steam and snow. */
export const puff = () => paint(64, 64, (c) => {
  const g = c.createRadialGradient(32, 32, 0, 32, 32, 32)
  g.addColorStop(0, '#fff')
  g.addColorStop(0.4, 'rgb(255 255 255/.5)')
  g.addColorStop(1, 'rgb(255 255 255/0)')
  c.fillStyle = g
  c.fillRect(0, 0, 64, 64)
})
