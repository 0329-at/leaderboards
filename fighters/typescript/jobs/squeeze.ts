import { Dice, fnv } from './kit.ts'

interface Leaf {
  count: number
  id: number
  left: null
  right: null
}

interface Branch {
  count: number
  id: number
  left: Tree
  right: Tree
}

type Tree = Leaf | Branch

interface Code {
  bits: number
  size: number
}

const plant = (data: Uint8Array) => {
  const counts = new Array<number>(256).fill(0)
  for (const byte of data) counts[byte]++
  const nodes = counts.map((count, id): Tree => ({ count, id, left: null, right: null })).filter(({ count }) => count)
  for (let id = 256; nodes.length > 1; id++) {
    nodes.sort((a, b) => b.count - a.count || b.id - a.id)
    const left = nodes.pop()!
    const right = nodes.pop()!
    nodes.push({ count: left.count + right.count, id, left, right })
  }
  return nodes[0]
}

const codes = ({ id, left, right }: Tree, bits: number, size: number, table: Code[]) => {
  if (left) {
    codes(left, bits << 1, size + 1, table)
    codes(right, bits << 1 | 1, size + 1, table)
  } else table[id] = { bits, size }
  return table
}

const pack = (data: Uint8Array, table: Code[]) => {
  const out: number[] = []
  let hold = 0
  let held = 0
  let total = 0
  for (const byte of data) {
    const { bits, size } = table[byte]
    hold = hold << size | bits
    held += size
    total += size
    while (held >= 8) {
      held -= 8
      out.push((hold >>> held) & 255)
    }
  }
  if (held) out.push((hold << (8 - held)) & 255)
  return { packed: Uint8Array.from(out), total }
}

const unpack = (packed: Uint8Array, total: number, tree: Tree, n: number) => {
  const out = new Uint8Array(n)
  let node = tree
  let made = 0
  for (let i = 0; i < total; i++) {
    node = ((packed[i >> 3] >> (7 - (i & 7))) & 1 ? node.right : node.left)!
    if (!node.left) {
      out[made++] = node.id
      node = tree
    }
  }
  return out
}

export const squeeze = (seed: number, n: number) => {
  const dice = new Dice(seed)
  const data = Uint8Array.from({ length: n }, () => (dice.roll() & dice.roll()) >>> 28)
  const tree = plant(data)
  const { packed, total } = pack(data, codes(tree, 0, 0, []))
  const back = unpack(packed, total, tree, n)
  return back.every((byte, i) => byte === data[i]) ? fnv(packed) ^ total : 0
}
