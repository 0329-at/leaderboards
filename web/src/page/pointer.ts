import { calm } from '../lib/storage'

const LIT = '.belt-card,.shelf button,.roster button,.controls button,.moveset button,.go'

/** Light, tilt and parallax follow the pointer. One frame at a time, mouse and pen only. */
export function followPointer(): void {
  let frame = 0
  document.addEventListener('pointermove', (e) => {
    if (e.pointerType === 'touch' || frame) return
    frame = window.requestAnimationFrame(() => {
      frame = 0
      if (!(e.target instanceof Element)) return
      const within = (node: Element) => {
        const r = node.getBoundingClientRect()
        return { x: (e.clientX - r.left) / r.width, y: (e.clientY - r.top) / r.height }
      }
      const node = e.target.closest<HTMLElement>(LIT)
      if (node) {
        const { x, y } = within(node)
        node.style.setProperty('--mx', `${(x * 100).toFixed(1)}%`)
        node.style.setProperty('--my', `${(y * 100).toFixed(1)}%`)
        node.style.setProperty('--tx', (x - 0.5).toFixed(3))
        node.style.setProperty('--ty', (y - 0.5).toFixed(3))
      }
      const stage = e.target.closest<HTMLElement>('.stage')
      stage?.style.setProperty('--px', (within(stage).x - 0.5).toFixed(3))
    })
  })
  document.addEventListener('click', (e) => {
    if (calm() || !e.detail || !(e.target instanceof Element) || !e.target.closest('button,.go,label,.belt-card')) return
    const spark = document.createElement('i')
    spark.className = 'burst'
    spark.style.left = `${e.clientX}px`
    spark.style.top = `${e.clientY}px`
    document.body.append(spark)
    window.setTimeout(() => spark.remove(), 500)
  })
}
