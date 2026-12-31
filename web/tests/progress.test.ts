import { afterEach, describe, expect, it, vi } from 'vitest'
import type { RingOptions } from '../src/ring/types'

/** A page with a 3D file that does what the test says. */
async function page(createRing: ((canvas: HTMLCanvasElement, options: RingOptions) => unknown) | null) {
  vi.resetModules()
  vi.stubEnv('DEV', false)
  vi.spyOn(HTMLCanvasElement.prototype, 'getContext').mockReturnValue({ getExtension: () => null } as never)
  vi.spyOn(document.head, 'append').mockImplementation((tag) => {
    if (createRing) Object.assign(window, { CompilerBench3D: { createRing } })
    setTimeout(() => (tag as HTMLScriptElement)[createRing ? 'onload' : 'onerror']?.(new Event('load') as never))
  })
  const canvas = document.body.appendChild(document.createElement('canvas'))
  return { canvas, options: { speed: () => 1, still: false }, ...(await import('../src/lib/ring')) }
}
afterEach(() => {
  vi.restoreAllMocks()
  vi.unstubAllEnvs()
  Reflect.deleteProperty(window, 'CompilerBench3D')
})

describe('progress of the stage', () => {
  it('follows the ring, and lets the others go once the first picture is up', async () => {
    let tell: (n: number) => void = () => {}
    const { canvas, options, openRing, progress, afterStage } = await page((_, o) => { tell = o.tell!; return {} })
    const opening = openRing(canvas, options)
    expect(progress.value).toBeGreaterThan(0)
    expect(await opening).not.toBeNull()
    const free = vi.fn()
    void afterStage().then(free)
    tell(0.5)
    await Promise.resolve()
    expect(progress.value).toBeGreaterThan(0.2)
    expect(progress.value).toBeLessThan(1)
    expect(free).not.toHaveBeenCalled()
    tell(1)
    await Promise.resolve()
    expect(progress.value).toBe(1)
    expect(free).toHaveBeenCalled()
    tell(0)
    expect(progress.value).toBe(0)
  })
  it('goes back to 0 when the file is missing', async () => {
    const { canvas, options, openRing, progress } = await page(null)
    expect(await openRing(canvas, options)).toBeNull()
    expect(progress.value).toBe(0)
  })
  it('goes back to 0 when the ring cannot be built', async () => {
    const { canvas, options, openRing, progress } = await page(() => { throw new Error('No 3D.') })
    expect(await openRing(canvas, options)).toBeNull()
    expect(progress.value).toBe(0)
  })
})
