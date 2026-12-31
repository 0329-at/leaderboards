import { body, dice, filter, finish, hz, mix, RATE, shape, silence } from './dsp'
import type { Peak, Wave } from './dsp'

/*
 * The chart on a language's page opens. A wheel of pipes and gun metal spins down with the ring,
 * a low chord rings out of it as the shape opens, each grade plucks one note, and a quiet verdict
 * settles when the ring locks. A bass holds it together. The times are those of RadarChart.vue.
 */
type At = (t: number) => number

const LOCK = 0.97
const SECS = 3.2
const TURN = Math.PI * 2
/** The shape opens on a tense chord, and the grades climb it. The verdict is an A, so that is home. */
const TENSE = [45, 51, 57, 60, 66]
const CLIMB = [57, 60, 63, 66, 69, 72]

const pluck = (attack: number, decay: number): At => (t) => Math.min(1, t / attack) * Math.exp(-Math.max(0, t - attack) / decay)

/** Rounds the corner of a wave where it jumps, so that nothing hisses. */
const corner = (p: number, d: number) => (p < d ? 2 * p / d - (p / d) ** 2 - 1 : p > 1 - d ? ((p - 1) / d + 1) ** 2 : 0)

function saw(freq: At, secs: number, start = 0): Wave {
  const x = silence(secs)
  let p = start % 1
  for (let i = 0; i < x.length; i++) {
    const d = freq(i / RATE) / RATE
    p = (p + d) % 1
    x[i] = 2 * p - 1 - corner(p, d)
  }
  return x
}

function triangle(freq: At, secs: number): Wave {
  const x = silence(secs)
  let p = 0
  for (let i = 0; i < x.length; i++) {
    p = (p + freq(i / RATE) / RATE) % 1
    x[i] = 1 - 4 * Math.abs(p - 0.5)
  }
  return x
}

/** The four-step filter of an old analogue synth. */
function growl(x: Wave, cut: At, res: number, push = 1): Wave {
  const out = silence(x.length / RATE)
  const s = [0, 0, 0, 0]
  for (let i = 0; i < x.length; i++) {
    const g = 1 - Math.exp(-TURN * cut(i / RATE) / RATE)
    const dry = x[i]! * push
    let v = Math.tanh(dry - res * 4 * (s[3]! - 0.4 * dry))
    for (let k = 0; k < 4; k++) v = s[k] = s[k]! + g * (v - s[k]!)
    out[i] = v * (1 + res)
  }
  return out
}

/** A tuned pipe: whatever goes in rings on. */
function pipe(x: Wave, freq: number, keep: number, dull: number): Wave {
  const y = silence(x.length / RATE)
  const n = RATE / freq
  const k = Math.floor(n)
  let low = 0
  for (let i = k + 1; i < y.length; i++) {
    low += dull * (y[i - k]! * (1 + k - n) + y[i - k - 1]! * (n - k) - low)
    y[i] = x[i]! + keep * low
  }
  return y
}

/** When each of the ring's squares passes: the curve of `radar-spin`, 1.1 seconds long. */
function squares(count: number): number[] {
  const out: number[] = []
  let u = 0
  for (let k = 0; k < count; k++) {
    while (3 * (1 - u) ** 2 * u * 0.62 + 3 * (1 - u) * u * u + u ** 3 < k / count) u += 0.0004
    out.push(1.1 * (3 * (1 - u) ** 2 * u * 0.12 + 3 * (1 - u) * u * u * 0.2 + u ** 3))
  }
  return out.filter((t) => t < LOCK - 0.04)
}

/** Pulses run down two iron pipes, and slow down with the picture. */
function ring(side: number): Wave {
  const r = dice(31)
  const x = silence(SECS)
  for (const t of squares(22)) mix(x, shape(saw(() => 190 + 40 * r(), 0.03), pluck(0.002, 0.008)), 0.8, t + (side > 0 ? 0.004 : 0))
  const y = mix(pipe(x, hz(33) * (1 + side * 0.003), 0.93, 0.35), pipe(x, hz(40) * (1 - side * 0.004), 0.9, 0.3), 0.6)
  return shape(growl(y, () => 1300, 0.1, 0.8), (t) => (t < 0.7 ? 1 - 0.35 * t : 0.755 * Math.max(0, 1 - (t - 0.7) / 0.32) ** 1.4))
}

/** Blued steel on blued steel. Many short dull notes at once, so none of them sings, and it never touches just once. */
function click(r: () => number, freq: number, weight: number): Wave {
  const x = silence(0.2)
  const touch = (at: number, loud: number, secs: number) => {
    let soft = 0
    for (let i = Math.round(at * RATE), n = 0; n < secs * 6 * RATE && i < x.length; i++, n++) {
      soft += 0.5 * (r() * 2 - 1 - soft)
      x[i] = x[i]! + soft * loud * Math.min(1, n / 12) * Math.exp(-n / RATE / secs)
    }
  }
  touch(0, 1, 0.0028)
  touch(0.005 + r() * 0.003, 0.45, 0.002)
  touch(0.012 + r() * 0.005, 0.2, 0.003)
  const steel = body(x, [1, 1.31, 1.74, 2.23, 2.9, 3.7, 4.6].map((k, n): Peak => [freq * k * (0.96 + r() * 0.08), 5 + n * 0.8, 1 / (1 + n * 0.45)]), 0.12)
  const thump = shape(triangle((t) => 88 * (1 + 0.8 * Math.exp(-t / 0.007)), 0.2), pluck(0.002, 0.03))
  return mix(finish(steel), thump, weight)
}

/** Two flat faces slide over each other. */
function slide(r: () => number, secs: number, freq: number): Wave {
  const x = silence(secs)
  let grain = 0
  for (let i = 0; i < x.length; i++) {
    if (i % 90 === 0) grain = 0.35 + 0.65 * r()
    x[i] = (r() * 2 - 1) * grain * Math.sin(Math.PI * i / x.length)
  }
  return finish(filter(body(x, [[freq, 3, 1], [freq * 1.7, 4, 0.6], [freq * 2.6, 4, 0.3]]), 'low', 1900))
}

/** A big revolver gets ready: the cylinder snaps shut, turns as fast as the ring, and the hammer is pulled back. */
function revolver(side: number): Wave {
  const r = dice(47)
  const x = silence(SECS)
  const put = (at: number, freq: number, weight: number, loud: number, pan = 0) => mix(x, click(r, freq, weight), loud * (1 + side * pan), at)
  put(0, 180, 0.9, 0.8, -0.2)
  put(0.042, 238, 0.7, 0.95, 0.2)
  for (const [i, t] of squares(26).entries()) {
    if (t < 0.1 || t > 0.76) continue
    // The pawl drops into the notch: the small part lifts, then the big part falls.
    put(t - 0.012, 403, 0, 0.13, 0.4 * Math.sin(i * 0.7))
    put(t, 288 + 18 * (i % 3), 0.22, 0.42, 0.4 * Math.sin(i * 0.7))
  }
  mix(x, slide(r, 0.11, 374), 0.2, 0.79)
  put(0.8, 274, 0.3, 0.5, 0.15)
  put(0.852, 310, 0.2, 0.4, 0.1)
  put(0.902, 194, 1, 1, 0)
  put(0.918, 252, 0.3, 0.5, 0)
  return filter(x, 'low', 3000)
}

/** The same iron pipes, blown open by one low growl. Each grade is a short pluck of its own pipe. */
function open(side: number): Wave {
  const swell: At = (t) => (t < 0.12 ? 0 : Math.min(1, (t - 0.12) / 0.16) ** 1.6 * Math.exp(-Math.max(0, t - 0.32) * 2.6))
  const rise = (off: number): At => (t) => hz(45) * off * (1 - 0.3 * Math.exp(-t * 9))
  const breath = shape(mix(saw(rise(1.004 * (1 + side * 0.003)), SECS, 0.1), saw(rise(0.993), SECS, 0.6), 0.6), swell)
  const chord = silence(SECS)
  for (const n of TENSE) mix(chord, pipe(breath, hz(n) * (1 + side * 0.002), 0.95, 0.5), 0.07)
  const x = growl(chord, (t) => 300 + 1800 * swell(t), 0.2)
  CLIMB.forEach((n, i) => {
    const tap = mix(silence(0.4), shape(saw(() => hz(n), 0.02), pluck(0.001, 0.006)))
    mix(x, pipe(tap, hz(n), 0.95, 0.45), 0.3 * (0.7 + 0.06 * i) * (1 + side * 0.35 * Math.sin(i * 2.2)), 0.4 + i * 0.065)
  })
  return x
}

/** The floor under everything: it starts on D, sinks home to A while the shape opens, and stays under the verdict. */
function bass(side: number): Wave {
  const note = (off: number): At => (t) => {
    const u = Math.min(1, Math.max(0, (t - 0.31) / 0.2))
    return hz(38 - 5 * u * u * (3 - 2 * u)) * (1 + off)
  }
  // The low note stays in the middle. The octave above is wide, and is what small speakers play.
  const x = mix(mix(triangle(note(0), SECS), saw(note(0.0015), SECS, 0.2), 0.8), saw((t) => 2 * note(side * 0.0025)(t), SECS, 0.4 + side * 0.1), 0.7)
  const cut: At = (t) => 230 + 650 * Math.min(1, t / 0.12) * Math.exp(-Math.max(0, t - 0.5) * 1.2) + (t < LOCK ? 0 : 380 * Math.exp(-(t - LOCK) / 0.25))
  return shape(growl(x, cut, 0.45, 1.2), (t) => Math.min(1, t / 0.05) * (0.8 + 0.2 * Math.min(1, t / 0.5)) * (t < LOCK ? 1 : Math.exp(-(t - LOCK) / 0.62)) * Math.min(1, (SECS - t) / 0.4))
}

/** One warm low note. It eases in, and takes its time to go. */
function verdict(side: number): Wave {
  const secs = SECS - LOCK
  const note = (n: number, off = 0): At => (t) => hz(n) * (1 + 0.25 * Math.exp(-t / 0.02)) * (1 + off)
  const x = mix(mix(triangle(note(45), secs), saw(note(45, side * 0.003), secs), 0.45), triangle(note(57), secs), 0.45)
  const y = shape(growl(x, (t) => 200 + 750 * Math.exp(-t / 0.2), 0.2), (t) => pluck(0.022, 0.55)(t) * Math.min(1, (secs - t) / 0.35))
  return mix(silence(SECS), y, 1, LOCK)
}

/** One dark hall for all of them, so they sound like one thing. */
function hall(x: Wave, side: number, secs: number): Wave {
  const r = dice(6 + side)
  let sum = silence(SECS)
  for (const d of [0.0297, 0.0371, 0.0411, 0.0437, 0.0533, 0.0617, 0.0689, 0.0787]) {
    const n = Math.round(d * (0.95 + r() * 0.1) * RATE)
    const g = 10 ** (-3 * d / secs)
    const y = silence(SECS)
    let low = 0
    for (let i = 0; i < y.length; i++) {
      low += 0.35 * ((i >= n ? y[i - n]! : 0) - low)
      y[i] = x[i]! + low * g
      sum[i] = sum[i]! + y[i]! / 8
    }
  }
  for (const d of [0.0051, 0.0126, 0.0017]) {
    const n = Math.round(d * (1 + side * 0.05) * RATE)
    const y = silence(SECS)
    for (let i = 0; i < y.length; i++) y[i] = -0.6 * sum[i]! + (i >= n ? sum[i - n]! + 0.6 * y[i - n]! : 0)
    sum = y
  }
  return filter(sum, 'high', 160)
}

/** `loud` is a layer's highest peak. These levels were set by ear. */
export const LAYERS = [
  { make: ring, wet: 0.12, hall: 0.7, loud: 0.27 },
  { make: revolver, wet: 0.1, hall: 0.6, loud: 0.12 },
  { make: bass, wet: 0.05, hall: 0.8, loud: 0.345 },
  { make: open, wet: 0.3, hall: 1.5, loud: 0.207 },
  { make: verdict, wet: 0.34, hall: 1.5, loud: 0.379 },
]

/** One layer for both ears. */
export function layer({ make, wet, hall: secs, loud }: (typeof LAYERS)[number]): [Wave, Wave] {
  const both = [-1, 1].map((side) => {
    const x = make(side)
    return filter(mix(x.slice(), hall(x, side, secs), wet), 'high', 40)
  }) as [Wave, Wave]
  let top = 1e-6
  for (const x of both) for (const v of x) top = Math.max(top, Math.abs(v))
  return both.map((x) => x.map((v, i) => v * loud / top * Math.min(1, (x.length - i) / 2000))) as [Wave, Wave]
}
