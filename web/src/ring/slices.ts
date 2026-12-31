/** Milliseconds of work before the page gets a turn. */
const SLICE = 8
let began = 0
const line: (() => void)[] = []
// A message comes back right after the page had its turn. A timer would add 4 milliseconds to every slice.
const bell = new MessageChannel()
bell.port1.onmessage = () => {
  began = performance.now()
  line.shift()?.()
  if (line.length) bell.port2.postMessage(0)
}
/**
 * Goes between two pieces of a long job. While there is time left the job goes on at once, otherwise clicks, scrolling and
 * drawing come first. Everybody waits in one line, so two long jobs never add up.
 */
export function breathe(): Promise<void> | void {
  if (performance.now() - began < SLICE) return
  return new Promise((go) => { if (line.push(go) === 1) bell.port2.postMessage(0) })
}
export const wait = (ms: number) => new Promise<void>((go) => { setTimeout(go, ms) })

/** Does one job after the other. A newer job takes the place of one with the same name that has not begun. `last` runs when nothing is left. */
export function createJobs(last: () => Promise<void> | void, failed: (why: unknown) => void) {
  const jobs = new Map<string, () => Promise<void> | void>()
  let busy: Promise<void> | null = null
  async function work() {
    try {
      // Whatever is asked for in one go is done together.
      await wait(0)
      while (jobs.size) {
        for (const [name, job] of jobs) {
          jobs.delete(name)
          await job()
          await breathe()
        }
        await last()
      }
    } catch (why) {
      jobs.clear()
      failed(why)
    }
    busy = null
  }
  return {
    add(name: string, job: () => Promise<void> | void) {
      jobs.set(name, job)
      busy ??= work()
    },
    /** Resolves when everything asked for so far is there. */
    idle: () => busy ?? Promise.resolve(),
    clear: () => jobs.clear(),
  }
}
