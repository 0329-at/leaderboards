export class Dice {
  x: number

  constructor(seed: number) { this.x = seed }

  roll() {
    this.x = (Math.imul(this.x, 1664525) + 1013904223) | 0
    return this.x
  }

  word() {
    let text = ''
    for (let k = 3 + (this.roll() >>> 30); k > 0; k--) text += String.fromCharCode(97 + ((this.roll() >>> 24) & 15))
    return text
  }
}

/** Takes bytes or plain ASCII text. */
export const fnv = (data: Uint8Array | string) => {
  let h = 2166136261
  if (typeof data === 'string') for (let i = 0; i < data.length; i++) h = Math.imul(h ^ data.charCodeAt(i), 16777619)
  else for (const byte of data) h = Math.imul(h ^ byte, 16777619)
  return h
}
