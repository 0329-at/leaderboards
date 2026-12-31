import { execFileSync } from 'node:child_process'
import page from '../../docs/index.html?raw'
import type { RawData } from '../src/lib/types'

let made = ''
/** The data in the published page. Until languages are measured nobody has a number, so these tests make some up. */
export function published(): RawData {
  made ||= /id="arena-data">(.*?)<\/script>/s.exec(page)?.[1] ?? ''
  if (!made) throw new Error('docs/index.html has no arena data. Run python3 arena.py render.')
  const data = JSON.parse(made) as RawData
  if (data.real.length) return data
  made = execFileSync('python3', ['../tests/pretend.py'], { encoding: 'utf8', maxBuffer: 2 ** 25 })
  return JSON.parse(made) as RawData
}
