let line: Promise<unknown> = Promise.resolve()
const frame = () => new Promise((go) => requestAnimationFrame(go))

/** Heavy work queues up here: whoever comes first may start right away, everybody after that gets a frame of their own. */
export function turn(): Promise<unknown> {
  const mine = line
  line = mine.then(frame)
  return mine
}
