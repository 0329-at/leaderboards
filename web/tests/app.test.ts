import { afterEach, beforeEach, expect, test, vi } from 'vitest'
import { createApp, nextTick } from 'vue'
import type { App as VueApp } from 'vue'
import App from '../src/App.vue'
import { headline, load } from '../src/lib/arena'
import { stage } from '../src/lib/bout'
import type { RawData, RawFighter, RawSkin } from '../src/lib/types'
import english from '../src/words/english.json'
import { published } from './page'

let app: VueApp
const $ = (q: string) => document.querySelector<HTMLElement>(q)!
const all = (q: string) => [...document.querySelectorAll<HTMLElement>(q)]
const text = (q: string) => $(q).textContent?.replace(/\s+/g, ' ').trim()
const raw = published()
const [one, two] = raw.ladder.map((r) => r.id) as [string, string]
const rookie = (id: string, name: string): RawFighter => ({ id, name, color: '#445566', moves: {}, skins: [{ id: `${id}-only`, name: 'only', how: 'Native code' }] })
const nobody = rookie('nobody', 'Nobody')
/** A language with more than one measured skin. */
const twins = raw.fighters.find((f) => f.skins.filter((k) => k.loads).length > 1)!
/** Six rounds never take longer than this. */
const WHOLE = 60_000

function open(data: RawData = published(), query = '', hash = '') {
  window.history.replaceState(null, '', `/${query}${hash}`)
  document.body.innerHTML = '<div id="app"></div>'
  app = createApp(App, { raw: data })
  app.mount('#app')
}
async function click(q: string) {
  $(q).click()
  await nextTick()
}
async function visit(hash: string) {
  window.location.hash = hash
  window.dispatchEvent(new Event('hashchange')) // happy-dom sends its own one too late
  await vi.advanceTimersByTimeAsync(20)
}

beforeEach(() => {
  vi.useFakeTimers()
  window.localStorage.clear()
})
afterEach(() => {
  app.unmount()
  vi.useRealTimers()
})

test('a skin is changed in the ring, and the link remembers it', async () => {
  open(published(), `?p1=${twins.id}`)
  const [first, second] = twins.skins as [RawSkin, RawSkin, ...RawSkin[]]
  expect($(`.hud .p1 [data-skin=${first.id}]`).getAttribute('aria-pressed')).toBe('true')
  await click(`.hud .p1 [data-skin=${second.id}]`)
  expect($(`.hud .p1 [data-skin=${second.id}]`).getAttribute('aria-pressed')).toBe('true')
  expect(window.location.search).toContain(`p1=${second.id}`)
  expect(all('.roster li')).toHaveLength(raw.fighters.length)
})

test('two skins of one language can fight, and go by the names of the skins', async () => {
  const [a, b] = twins.skins as [RawSkin, RawSkin, ...RawSkin[]]
  open(published(), `?p1=${a.id}&p2=${b.id}`)
  await click('.fight')
  await vi.advanceTimersByTimeAsync(WHOLE)
  expect(text('.fight')).toBe('Rematch')
  expect(['Draw', `${a.name} wins`, `${b.name} wins`].some((head) => text('.call')!.includes(head))).toBe(true)
  // Whole words: "GCC wins" also ends in a C.
  expect(text('.log')!.split(/[\s,:.]+/)).not.toContain(twins.name)
})

test('a full fight plays six rounds and ends on the decided result', async () => {
  open(published(), `?p1=${one}&p2=${two}`)
  const data = load(published())
  const due = stage(data, [one, two].map((id) => data.fighters.find((f) => f.lang === id)!) as never)
  await click('.fight')
  expect(text('.fight')).toBe('Skip')
  await vi.advanceTimersByTimeAsync(WHOLE)
  expect(text('.fight')).toBe('Rematch')
  expect(text('.call')).toContain(due.outcome.head)
  expect(all('.log li')).toHaveLength(8)
  expect(all('.tape .done')).toHaveLength(6)
})

test('the round being fought is marked on the tape and the radar, and never in sparring', async () => {
  open(published(), `?p1=${one}&p2=${two}`)
  await click('.fight')
  await vi.advanceTimersByTimeAsync(2050)
  expect(all('.tape [aria-current=step]')).toHaveLength(1)
  expect(text('.tape .now small')).toContain('Round 1')
  expect(all('.radar text.now').map((n) => n.textContent)).toEqual([english[`axis.${raw.axes[0]!.id}`]])
  app.unmount()
  open({ ...published(), fighters: [nobody, ...raw.fighters] }, `?p1=nobody&p2=${one}`)
  await click('.fight')
  await vi.advanceTimersByTimeAsync(3200)
  expect(text('.call')).toContain('Sparring')
  expect(all('.radar .now, .tape .now')).toHaveLength(0)
})

test('life only ever goes down, and the loser has less of it', async () => {
  open(published(), `?p1=${one}&p2=${raw.ladder.at(-1)!.id}`)
  const life = () => all('.life').map((n) => Number(n.getAttribute('aria-valuenow')))
  await click('.fight')
  let last = life()
  expect(last).toEqual([100, 100])
  for (let t = 0; t < WHOLE; t += 1000) {
    await vi.advanceTimersByTimeAsync(1000)
    const now = life()
    expect(now.every((v, i) => v <= last[i]!)).toBe(true)
    last = now
  }
  expect(last[0]).toBeGreaterThan(last[1]!)
}, 20_000)

test('picking someone else resets the ring, and the link carries the matchup', async () => {
  open(published(), `?p1=${one}&p2=${two}`)
  await click('.fight')
  await click('.fight')
  expect(text('.fight')).toBe('Rematch')
  await click(`[data-id=${raw.ladder[2]!.id}]`)
  expect(all('.stage .ko')).toHaveLength(0)
  expect(text('.fight')).toBe('Fight')
  expect(window.location.search).toContain(`p1=${raw.ladder[2]!.id}`)
})

test('recolouring follows the fighter, is remembered, and can be undone', async () => {
  open(published(), '?p1=rust&p2=go')
  const own = $('.app').style.getPropertyValue('--p1')
  const input = $('.hud .p1 .paint') as HTMLInputElement
  input.value = '#22aa55'
  input.dispatchEvent(new Event('input'))
  await nextTick()
  expect($('.app').style.getPropertyValue('--p1')).toBe('#22aa55')
  expect(window.localStorage.getItem('colours')).toBe('{"rust":"#22aa55"}')
  await click('.hud .p1 .unpaint')
  expect($('.app').style.getPropertyValue('--p1')).toBe(own)
  expect(window.localStorage.getItem('colours')).toBeNull()
})

test('the rankings list everybody measured, best first, and keep leave nobody out', async () => {
  open(published(), '', '#/rankings')
  const names = all('.rungs .id b').map((n) => n.textContent)
  expect(names).toEqual(raw.ladder.map((r) => raw.fighters.find((f) => f.id === r.id)!.name))
  expect(all('.podium li')).toHaveLength(3)
  expect(all('.belts .belt-card')).toHaveLength(6)
  expect(all('.map').length).toBeGreaterThan(1)
  await visit('#/rankings/startup')
  const data = load(published())
  const at = data.axes.findIndex((a) => a.id === 'startup')
  const quickest = data.fighters.filter((f) => f.loads).toSorted((a, b) => a.loads![at]! - b.loads![at]!)[0]!
  if (!data.holders[at]) expect(all('.rungs .total b')[0]!.textContent).toBe(headline(data, quickest, at))
  expect(all('.belt-card.on')).toHaveLength(1)
})

test('every fighter has a page, and Fight there starts the bout in the ring', async () => {
  open()
  for (const f of raw.fighters) {
    await visit(`#/fighter/${f.id}`)
    expect(text('.bill h1')).toBe(f.name)
    expect(all('.stats li')).toHaveLength(6)
    expect(all('.duels li')).toHaveLength(raw.fighters.length + f.skins.length - 2)
  }
  await visit(`#/fighter/${one}`)
  await click('.duels .go')
  await vi.advanceTimersByTimeAsync(1700)
  expect(window.location.hash).toBe('#/')
  expect(text('.fight')).toBe('Skip')
  expect(all('.hud .name')[0]!.textContent).toBe(raw.fighters.find((f) => f.id === one)!.name)
})

test('a page for one skin opens with that skin on', async () => {
  const second = twins.skins[1]!
  open(published(), '', `#/fighter/${second.id}`)
  expect(text('.bill h1')).toBe(twins.name)
  expect(text('.bill .how')).toContain(second.how)
  expect(all('.bill .skins button')).toHaveLength(twins.skins.length)
  await click(`.bill [data-skin=${twins.skins[0]!.id}]`)
  await visit(window.location.hash)
  expect(text('.bill .how')).toContain(twins.skins[0]!.how)
})

test('a fighter nobody measured says so and shows no numbers', async () => {
  open({ ...published(), fighters: [...raw.fighters, nobody] }, '', '#/fighter/nobody')
  expect(text('.rank')).toContain('Unranked')
  expect(all('.stats b').map((n) => n.textContent)).toEqual(['?', '?', '?', '?', '?', '?'])
  await visit('#/rules')
  expect(all('.cards li')).toHaveLength(6)
  await visit('#/fighter/who')
  expect($('.game')).toBeTruthy()
})

test('adding a fighter goes straight to the guide on GitHub', () => {
  open()
  expect(text('.join')).toBe('Add your fighter')
  expect($('.join').getAttribute('href')).toBe('https://github.com/CompilerBench/leaderboards/blob/main/CONTRIBUTING.md')
})

test('names are text, never markup', () => {
  const data = published()
  data.fighters.push(rookie('x', '</script><img src=x onerror=alert(1)>'))
  open(data, '?p1=x')
  expect(all('#app img')).toHaveLength(0)
  expect(text('.hud .p1 .name')).toContain('<img')
})

test('hundreds of languages fit, and search narrows them', async () => {
  const data = published()
  for (let i = 0; i < 300; i += 1) data.fighters.push(rookie(`lang-${i}`, `Lang ${i}`))
  open(data)
  expect(all('.roster li')).toHaveLength(data.fighters.length)
  expect(all('.shelf li').length).toBeLessThanOrEqual(6)
  const search = $('.sift input') as HTMLInputElement
  search.value = 'lang 29'
  search.dispatchEvent(new Event('input'))
  await nextTick()
  expect(all('.roster li')).toHaveLength(11)
})

test('whoever lost can be played by hand, and the ladder does not care', async () => {
  open(published(), `?p1=${one}&p2=${two}`)
  await vi.advanceTimersByTimeAsync(20)
  expect(text('.controls .play')).toBe(english['play.start'])
  await click('.controls .fight')
  await vi.advanceTimersByTimeAsync(WHOLE)
  const loser = $('.fighter.p1').classList.contains('ko') ? 1 : 2
  expect(text('.controls .play')).toContain('Not happy seeing')
  const ladder = text('.roster')
  const tape = all('.hud .life').map((e) => e.getAttribute('aria-valuenow'))
  await click('.controls .play')
  expect($(`.hud .p${loser} .you`)).toBeTruthy()
  expect($('.controls .fight')).toBeNull()
  expect(all('.hud .life').map((e) => e.getAttribute('aria-valuenow'))).toEqual(['100', '100'])
  expect(tape).not.toEqual(['100', '100'])
  await vi.advanceTimersByTimeAsync(3000)
  expect(Number(text('.count b'))).toBeLessThan(60)
  window.dispatchEvent(new KeyboardEvent('keydown', { code: 'Escape' }))
  await nextTick()
  expect($('.count')).toBeNull()
  expect($('.controls .fight')).toBeTruthy()
  expect(text('.roster')).toBe(ladder)
})

test('picking somebody else ends the game', async () => {
  open()
  await click('.controls .play')
  expect($('.count')).toBeTruthy()
  await click('.roster li:last-child button')
  expect($('.count')).toBeNull()
})
