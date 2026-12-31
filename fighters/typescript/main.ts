import { createInterface } from 'node:readline'
import { base64 } from './jobs/base64.ts'
import { bigint } from './jobs/bigint.ts'
import { csv } from './jobs/csv.ts'
import { dates } from './jobs/dates.ts'
import { digest } from './jobs/digest.ts'
import { files } from './jobs/files.ts'
import { json } from './jobs/json.ts'
import { life } from './jobs/life.ts'
import { lru } from './jobs/lru.ts'
import { markdown } from './jobs/markdown.ts'
import { matrix } from './jobs/matrix.ts'
import { mix } from './jobs/mix.ts'
import { nbody } from './jobs/nbody.ts'
import { parse } from './jobs/parse.ts'
import { regex } from './jobs/regex.ts'
import { route } from './jobs/route.ts'
import { shapes } from './jobs/shapes.ts'
import { sieve } from './jobs/sieve.ts'
import { snapshots } from './jobs/snapshots.ts'
import { sort } from './jobs/sort.ts'
import { squeeze } from './jobs/squeeze.ts'
import { trees } from './jobs/trees.ts'
import { vm } from './jobs/vm.ts'
import { words } from './jobs/words.ts'

const jobs: Record<string, (...numbers: number[]) => number> = {
  base64, bigint, csv, dates, digest, files, json, life, lru, markdown, matrix, mix,
  nbody, parse, regex, route, shapes, sieve, snapshots, sort, squeeze, trees, vm, words,
}

for await (const line of createInterface({ input: process.stdin })) {
  const [job, ...numbers] = line.split(' ')
  const answer = jobs[job](...numbers.map((n) => Number(n) | 0))
  console.log((answer >>> 0).toString(16).padStart(8, '0'))
}
