import { afterEach, beforeAll, expect, test, vi } from 'vitest'
import { prefer } from '../src/lib/tongues'
import { TONGUES, WORDS, learn, speak, start, t, tongue } from '../src/lib/words'
import english from '../src/words/english.json'
import { load } from '../src/lib/arena'
import { meeting, quip } from '../src/lib/showtime'
import { published } from './page'

const raw = published()
const holes = (text: string) => [...text.matchAll(/\{\w+\}/g)].map((m) => m[0]).toSorted()
const files = Object.keys(import.meta.glob('../src/words/*.json')).map((path) => /(\w+)\.json$/.exec(path)![1]!)
beforeAll(async () => { await Promise.all(files.map(learn)) })
afterEach(() => { tongue.value = 'english' })

test('the menu lists every file, and nothing else', () => {
  expect(TONGUES.map((l) => l.code).toSorted()).toEqual(files.toSorted())
})

test('every translation keeps the same blanks and invents no tokens', () => {
  const extra = (key: string) => /^(move|talk|how)\./.test(key)
  for (const [code, words] of Object.entries(WORDS)) {
    for (const [key, text] of Object.entries(words)) {
      if (extra(key)) continue
      expect(Object.keys(english), `${code}: ${key}`).toContain(key)
      expect(holes(text as string), `${code}: ${key}`).toEqual(holes(english[key as keyof typeof english]))
    }
  }
})

test('trash talk stays free of digits in every language', () => {
  for (const [code, words] of Object.entries(WORDS)) {
    for (const [key, lines] of Object.entries(words)) {
      if (!key.startsWith('talk.')) continue
      for (const line of lines as string[]) {
        expect(line, `${code}: ${key}`).not.toMatch(/\d/)
        expect(line.length, `${code}: ${line}`).toBeLessThanOrEqual(64)
        for (const hole of holes(line)) expect(['{me}', '{them}'], `${code}: ${key}`).toContain(hole)
      }
    }
  }
})

test('translations are complete, and nobody talks two languages at once', () => {
  const data = load(raw)
  const moods = Object.keys(data.show.anyone) as (keyof typeof data.show.anyone)[]
  for (const [code, words] of Object.entries(WORDS)) {
    if (code === 'english') continue
    expect(Object.keys(english).filter((key) => !words[key]), code).toEqual([])
    tongue.value = code
    const mine = new Set(Object.entries(words).filter(([key]) => key.startsWith('talk.')).flatMap(([, lines]) => lines as string[]).map((line) => line.replace(/\{\w+\}/g, '')))
    for (const mood of moods) {
      for (const me of data.fighters) {
        const them = data.fighters.find((f) => f.lang !== me.lang)!
        const said = quip(data, me, them, mood).replaceAll(them.name, '').replaceAll(me.name, '')
        expect([...mine].some((line) => line.replaceAll(them.name, '').replaceAll(me.name, '') === said), `${code} ${mood}: ${said}`).toBe(true)
      }
    }
  }
})

test('every stat, part and program has its words', () => {
  const keys = [
    ...raw.axes.flatMap(({ id, parts }) => [`axis.${id}`, `axis.${id}.belt`, `axis.${id}.win`, `axis.${id}.about`, ...parts.map((p) => `part.${p.id}`)]),
    ...Object.entries(raw.groups).flatMap(([group, jobs]) => [`part.${group}`, ...jobs.map((j) => `job.${j}`)]), ...raw.chores.map((j) => `job.${j}`),
  ]
  for (const key of keys) expect(Object.keys(english)).toContain(key)
})

test('the link wins, then your last choice, then your browser', () => {
  expect(prefer('english', null, ['xx'])).toBe('english')
  expect(prefer('klingon', null, ['xx', 'en-GB'])).toBe('english')
  if (TONGUES.length > 1) {
    expect(prefer(null, 'japanese', ['ko'])).toBe('japanese')
    expect(prefer(null, null, ['ko-KR'])).toBe('koreana')
    expect(prefer(null, null, ['zh-Hant-HK'])).toBe('tchinese')
    expect(prefer(null, null, ['zh-Hans-HK'])).toBe('schinese')
    expect(prefer(null, null, ['zh'])).toBe('schinese')
  }
})

test('the page waits for its language, and stays as it is when that never comes', async () => {
  window.localStorage.clear()
  vi.spyOn(navigator, 'languages', 'get').mockReturnValue(['ja'])
  const begun = start()
  expect(tongue.value).toBe('english')
  expect(await begun).toBe(true)
  expect([tongue.value, document.documentElement.lang]).toEqual(['japanese', 'ja'])
  // A file that can't be had: nothing changes, and nothing is remembered.
  await speak('klingon').catch(() => {})
  expect(tongue.value).toBe('japanese')
  expect(window.localStorage.getItem('language')).toBeNull()
  // The last choice wins, whatever arrives first.
  await Promise.all([speak('korean').catch(() => {}), speak('german')])
  expect([tongue.value, window.localStorage.getItem('language')]).toEqual(['german', 'german'])
  vi.restoreAllMocks()
  window.localStorage.clear()
})

test('a token nobody translated falls back to English', () => {
  tongue.value = 'nowhere'
  expect(t('select.turn', { n: 2 })).toBe('Player 2, pick')
})

test('old rivals talk to each other, and only to each other', () => {
  const data = load(raw)
  const by = (lang: string) => data.fighters.find((f) => f.lang === lang)!
  const [java, ts, go] = [by('java'), by('typescript'), by('go')]
  const { java: ours, typescript: theirs } = data.show.rivals['java+typescript']!
  for (let i = 0; i < 20; i++) {
    const { first, lines } = meeting(data, [ts, java])!
    expect(first).toBe(1)
    const at = ours!.meet!.indexOf(lines[0])
    expect(at).toBeGreaterThanOrEqual(0)
    expect(lines[1]).toBe(theirs!.meet![at])
  }
  const heard = (them: typeof go) => new Set(Array.from({ length: 80 }, () => quip(data, java, them, 'win')))
  expect(heard(ts)).toContain(ours!.win![0])
  expect(heard(go)).not.toContain(ours!.win![0])
  expect(meeting(data, [java, java])).toBeNull()
  // Nobody hears about a language that hasn't joined.
  for (const key of Object.keys(data.show.rivals)) for (const lang of key.split('+')) expect(raw.fighters.map((f) => f.id)).toContain(lang)
})

test('no two animations share a name, because the last one would win everywhere', () => {
  const files = import.meta.glob<string>(['../src/**/*.vue', '../src/**/*.css'], { query: '?raw', import: 'default', eager: true })
  const names = Object.values(files).flatMap((text) => [...text.matchAll(/@keyframes ([\w-]+)/g)].map((m) => m[1]!))
  expect(names.length).toBeGreaterThan(20)
  expect(names.filter((name, i) => names.indexOf(name) !== i)).toEqual([])
})
