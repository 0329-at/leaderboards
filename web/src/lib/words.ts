import { computed, ref } from 'vue'
import english from '../words/english.json'
import { keep, recall } from './storage'

/**
 * How Steam does it: every language is one file of tokens named after its Steam code, a token that
 * nobody translated yet falls back to English, and the menu shows each language in its own words.
 */
export type Token = keyof typeof english
export type Words = Partial<Record<Token, string>> & Record<string, string | string[] | undefined>
interface Tongue { code: string; web: string; name: string; words: Words }

const files = import.meta.glob<Words>('../words/*.json', { eager: true, import: 'default' })
/** Steam's own code, the code browsers use, and the name its speakers use. */
const KNOWN = [
  ['english', 'en', 'English'], ['schinese', 'zh-CN', '简体中文'], ['tchinese', 'zh-TW', '繁體中文'], ['japanese', 'ja', '日本語'],
  ['koreana', 'ko', '한국어'], ['german', 'de', 'Deutsch'], ['spanish', 'es', 'Español'], ['french', 'fr', 'Français'],
  ['brazilian', 'pt-BR', 'Português - Brasil'], ['russian', 'ru', 'Русский'],
] as const
export const TONGUES: Tongue[] = KNOWN.flatMap(([code, web, name]) => {
  const words = files[`../words/${code}.json`]
  return words ? [{ code, web, name, words }] : []
})

/** What the link asks for, then what you chose before, then what your browser speaks. */
export function prefer(asked: string | null, saved: string | null, browser: readonly string[]): string {
  const has = (code: string | null) => TONGUES.find((t) => t.code === code)?.code
  const chosen = has(asked) ?? has(saved)
  if (chosen) return chosen
  for (const want of browser) {
    const low = want.toLowerCase()
    if (/^zh\b(?!.*hans).*(tw|hk|mo|hant)/.test(low)) return has('tchinese') ?? 'english'
    const found = TONGUES.find((t) => t.web.toLowerCase() === low) ?? TONGUES.find((t) => t.web.toLowerCase().split('-')[0] === low.split('-')[0])
    if (found) return found.code
  }
  return 'english'
}

export const tongue = ref('english')
const now = computed(() => TONGUES.find((t) => t.code === tongue.value) ?? TONGUES[0]!)

function wear(code: string) {
  tongue.value = code
  document.documentElement.lang = now.value.web
}
export function start() {
  wear(prefer(new URLSearchParams(window.location.search).get('l'), recall('language'), navigator.languages ?? []))
}
export function speak(code: string) {
  wear(code)
  keep('language', code)
  // A link somebody sent you must not win over what you just picked.
  const url = new URL(window.location.href)
  if (!url.searchParams.has('l')) return
  url.searchParams.set('l', code)
  try {
    window.history.replaceState(null, '', url)
  } catch { /* file:// pages may refuse */ }
}

const fill = (text: string, given: Record<string, string | number>) => text.replace(/\{(\w+)\}/g, (all, key: string) => String(given[key] ?? all))
export const t = (key: Token, given: Record<string, string | number> = {}) => fill(now.value.words[key] ?? english[key] ?? key, given)
/** For tokens built from data, such as a special move. The data brings its own English. */
export const say = (key: string, fallback: string) => { const word = now.value.words[key]; return typeof word === 'string' ? word : fallback }
/** Trash talk is a list of lines per mood. A language that has its own never mixes in English ones. */
export function talk(key: string, english: string[] | undefined): string[] | undefined {
  const lines = now.value.words[key]
  return Array.isArray(lines) ? lines : now.value.words['talk.enter'] ? undefined : english
}

export const count = (n: number) => n.toLocaleString(now.value.web)
export const decimal = (n: number, digits: number) => n.toLocaleString(now.value.web, { minimumFractionDigits: digits, maximumFractionDigits: digits, useGrouping: digits === 0 })
