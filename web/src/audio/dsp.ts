/** Small signal tools. Everything here is plain arithmetic on arrays, so it also runs in tests. */
export const RATE = 32000
export type Wave = Float32Array<ArrayBuffer>
export type Dice = () => number

export const hz = (midi: number) => 440 * 2 ** ((midi - 69) / 12)
export const silence = (secs: number): Wave => new Float32Array(Math.round(secs * RATE))

/** Repeatable randomness: the same drum hit comes out the same on every visit. */
export function dice(seed: number): Dice {
  let s = seed >>> 0
  return () => {
    s = (s + 0x6d2b79f5) >>> 0
    let t = Math.imul(s ^ (s >>> 15), 1 | s)
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296
  }
}

/** Fills a new wave from a function of time in seconds. */
export function draw(secs: number, f: (t: number, i: number) => number): Wave {
  const out = silence(secs)
  for (let i = 0; i < out.length; i++) out[i] = f(i / RATE, i)
  return out
}
export const noise = (secs: number, rnd: Dice) => draw(secs, () => rnd() * 2 - 1)

export function mix(into: Wave, x: Wave, gain = 1, at = 0): Wave {
  const start = Math.round(at * RATE)
  const end = Math.min(x.length, into.length - start)
  for (let i = 0; i < end; i++) into[start + i] = into[start + i]! + x[i]! * gain
  return into
}

export function shape(x: Wave, gain: (t: number) => number): Wave {
  for (let i = 0; i < x.length; i++) x[i] = x[i]! * gain(i / RATE)
  return x
}

export const drive = (x: Wave, amount: number): Wave => x.map((v) => Math.tanh(v * amount + 0.12) - 0.119)

/** Removes any constant offset, scales to a set peak, and fades the last few milliseconds so nothing ends in a click. */
export function finish(x: Wave, level = 0.9): Wave {
  let top = 0, before = 0, flat = 0
  for (let i = 0; i < x.length; i++) {
    const v = x[i]!
    flat = v - before + 0.9955 * flat
    before = v
    x[i] = flat
  }
  for (const v of x) top = Math.max(top, Math.abs(v))
  const tail = Math.min(x.length, 256)
  for (let i = 0; i < x.length; i++) x[i] = x[i]! * (level / (top || 1)) * Math.min(1, (x.length - i) / tail)
  return x
}

/** Attack, then an exponential fall to -60 dB at `t60`. */
export const strike = (t60: number, attack = 0.001) => (t: number) => Math.min(1, t / attack) * 10 ** (-3 * t / t60)
/** Attack and hold. Whoever plays the note decides when it stops. */
export const hold = (attack: number, settle = 0.75) => (t: number) => (t < attack ? (t / attack) ** 1.4 : settle + (1 - settle) * Math.exp(-(t - attack) * 5))

export function filter(x: Wave, kind: 'low' | 'high' | 'band', freq: number, q = 0.7): Wave {
  const w = 2 * Math.PI * Math.min(freq, RATE * 0.46) / RATE
  const cos = Math.cos(w)
  const alpha = Math.sin(w) / (2 * q)
  const a0 = 1 + alpha
  const [b0, b1, b2] = kind === 'low' ? [(1 - cos) / 2, 1 - cos, (1 - cos) / 2]
    : kind === 'high' ? [(1 + cos) / 2, -1 - cos, (1 + cos) / 2] : [alpha, 0, -alpha]
  const out = new Float32Array(x.length)
  let x1 = 0, x2 = 0, y1 = 0, y2 = 0
  for (let i = 0; i < x.length; i++) {
    const v = x[i]!
    const y = (b0 * v + b1 * x1 + b2 * x2 + 2 * cos * y1 - (1 - alpha) * y2) / a0
    x2 = x1; x1 = v; y2 = y1; y1 = y
    out[i] = y
  }
  return out
}

export type Peak = [freq: number, q: number, gain: number]
/** A body, a room or a mouth: several resonances side by side. */
export function body(x: Wave, peaks: Peak[], dry = 0): Wave {
  const out = new Float32Array(x.length)
  if (dry) mix(out, x, dry)
  for (const [freq, q, gain] of peaks) mix(out, filter(x, 'band', freq, q), gain)
  return out
}

/** A real string: a burst of noise runs round a loop as long as the note, losing its edge on every lap. */
export function string(freq: number, secs: number, rnd: Dice, { t60 = 2, soft = 0.4, bright = 0.6, pick = 0.13 } = {}): Wave {
  const period = RATE / freq - soft
  const n = Math.max(2, Math.floor(period - 0.1))
  const part = period - n
  const a = (1 - part) / (1 + part)
  const burst = new Float32Array(n)
  let held = 0
  for (let i = 0; i < n; i++) burst[i] = held += bright * (rnd() * 2 - 1 - held)
  const gap = Math.max(1, Math.round(n * pick))
  const loss = 10 ** (-3 / (freq * t60))
  const out = silence(secs)
  let inBefore = 0, outBefore = 0
  for (let i = 0; i < out.length; i++) {
    if (i < n) {
      out[i] = burst[i]! - burst[(i + n - gap) % n]!
      continue
    }
    const v = (1 - soft) * out[i - n]! + soft * (out[i - n - 1] ?? 0)
    outBefore = a * v + inBefore - a * outBefore
    inBefore = v
    out[i] = loss * outBefore
  }
  return out
}

/** Struck metal, wood or skin: each partial rings at its own ratio and dies in its own time. */
export function modes(freq: number, secs: number, partials: [ratio: number, gain: number, t60: number][], bend = 0): Wave {
  const out = silence(secs)
  for (const [ratio, gain, t60] of partials) {
    if (freq * ratio > RATE * 0.46) continue
    let phase = 0
    const fall = 10 ** (-3 / (t60 * RATE))
    let level = gain
    for (let i = 0; i < out.length && level > 1e-5; i++) {
      phase += 2 * Math.PI * freq * ratio * (1 + bend * Math.exp(-i / (RATE * 0.035))) / RATE
      out[i] = out[i]! + Math.sin(phase) * level
      level *= fall
    }
  }
  return out
}

/** Several players on one note. Nobody is quite in tune, in time, or shaking at the same speed. */
export function section(freq: number, secs: number, rnd: Dice, { players = 5, detune = 9, vibrato = 0.004, late = 0.03, glide = (): number => 1 }: { players?: number; detune?: number; vibrato?: number; late?: number; glide?: (t: number) => number } = {}): Wave {
  const out = silence(secs)
  for (let p = 0; p < players; p++) {
    const own = freq * 2 ** ((rnd() * 2 - 1) * detune / 1200)
    const speed = 4.6 + rnd() * 1.6
    const offset = rnd() * 7
    const wait = Math.round(rnd() * late * RATE)
    let phase = rnd()
    for (let i = wait; i < out.length; i++) {
      const t = (i - wait) / RATE
      const shake = 1 + vibrato * Math.min(1, t * 2.5) * Math.sin(speed * 6.283 * t + offset)
      const step = own * shake * glide(t) / RATE
      phase += step
      if (phase >= 1) phase -= 1
      let v = 2 * phase - 1
      // Round off the corner of the saw, so high notes do not fizz.
      if (phase < step) v -= -((phase / step - 1) ** 2)
      else if (phase > 1 - step) v -= ((phase - 1) / step + 1) ** 2
      out[i] = out[i]! + v / players
    }
  }
  return out
}
