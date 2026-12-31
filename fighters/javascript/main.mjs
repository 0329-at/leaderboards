import { createInterface } from 'node:readline'
import { base64 } from './jobs/base64.mjs'
import { bigint } from './jobs/bigint.mjs'
import { csv } from './jobs/csv.mjs'
import { dates } from './jobs/dates.mjs'
import { digest } from './jobs/digest.mjs'
import { files } from './jobs/files.mjs'
import { json } from './jobs/json.mjs'
import { life } from './jobs/life.mjs'
import { lru } from './jobs/lru.mjs'
import { markdown } from './jobs/markdown.mjs'
import { matrix } from './jobs/matrix.mjs'
import { mix } from './jobs/mix.mjs'
import { nbody } from './jobs/nbody.mjs'
import { parse } from './jobs/parse.mjs'
import { regex } from './jobs/regex.mjs'
import { route } from './jobs/route.mjs'
import { shapes } from './jobs/shapes.mjs'
import { sieve } from './jobs/sieve.mjs'
import { snapshots } from './jobs/snapshots.mjs'
import { sort } from './jobs/sort.mjs'
import { squeeze } from './jobs/squeeze.mjs'
import { trees } from './jobs/trees.mjs'
import { vm } from './jobs/vm.mjs'
import { words } from './jobs/words.mjs'

const jobs = {
  base64, bigint, csv, dates, digest, files, json, life, lru, markdown, matrix, mix,
  nbody, parse, regex, route, shapes, sieve, snapshots, sort, squeeze, trees, vm, words,
}

for await (const line of createInterface({ input: process.stdin })) {
  const [job, ...numbers] = line.split(' ')
  const answer = jobs[job](...numbers.map((n) => Number(n) | 0))
  console.log((answer >>> 0).toString(16).padStart(8, '0'))
}
