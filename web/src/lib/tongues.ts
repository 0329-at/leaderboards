import { recall } from './storage'

/** Steam's own code, the code browsers use, and the name its speakers use. */
export const TONGUES = [
  ['english', 'en', 'English'], ['schinese', 'zh-CN', '简体中文'], ['tchinese', 'zh-TW', '繁體中文'], ['japanese', 'ja', '日本語'],
  ['koreana', 'ko', '한국어'], ['german', 'de', 'Deutsch'], ['spanish', 'es', 'Español'], ['french', 'fr', 'Français'],
  ['brazilian', 'pt-BR', 'Português - Brasil'], ['russian', 'ru', 'Русский'],
].map(([code, web, name]) => ({ code: code!, web: web!, name: name! }))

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
/** This visitor's language. */
export const wish = () => prefer(new URLSearchParams(window.location.search).get('l'), recall('language'), navigator.languages ?? [])
