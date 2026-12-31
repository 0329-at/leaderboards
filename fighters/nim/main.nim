import std/[sequtils, strutils]
import jobs/[
  base64, bigint, csv, dates, digest, files, json, life, lru, markdown, matrix, mix,
  nbody, parse, regex, route, shapes, sieve, snapshots, sort, squeeze, trees, vm, words
]

proc answer(job: string, n: seq[uint32]): uint32 =
  case job
  of "base64": base64.run(n[0], n[1])
  of "bigint": bigint.run(n[0], n[1], n[2])
  of "csv": csv.run(n[0], n[1])
  of "dates": dates.run(n[0], n[1])
  of "digest": digest.run(n[0], n[1], n[2])
  of "files": files.run(n[0], n[1])
  of "json": json.run(n[0], n[1])
  of "life": life.run(n[0], n[1], n[2])
  of "lru": lru.run(n[0], n[1], n[2])
  of "markdown": markdown.run(n[0], n[1])
  of "matrix": matrix.run(n[0], n[1])
  of "mix": mix.run(n[0], n[1])
  of "nbody": nbody.run(n[0], n[1])
  of "parse": parse.run(n[0], n[1], n[2])
  of "regex": regex.run(n[0], n[1])
  of "route": route.run(n[0], n[1])
  of "shapes": shapes.run(n[0], n[1])
  of "sieve": sieve.run(n[0], n[1])
  of "snapshots": snapshots.run(n[0], n[1])
  of "sort": sort.run(n[0], n[1])
  of "squeeze": squeeze.run(n[0], n[1])
  of "trees": trees.run(n[0], n[1], n[2])
  of "vm": vm.run(n[0], n[1])
  of "words": words.run(n[0], n[1])
  else: quit "no job called " & job

for line in stdin.lines:
  let question = line.splitWhitespace
  echo answer(question[0], question[1 .. ^1].mapIt(it.parseUInt.uint32)).toHex.toLowerAscii
