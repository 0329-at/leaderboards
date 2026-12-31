interface Leaf {
  left: null
  right: null
  value: number
}

interface Branch {
  left: Tree
  right: Tree
  value: number
}

type Tree = Leaf | Branch

const grow = (depth: number, value: number): Tree => {
  if (depth === 0) return { left: null, right: null, value }
  const x = (Math.imul(value, 1664525) + 1013904223) | 0
  return { left: grow(depth - 1, x), right: grow(depth - 1, (x + 1) | 0), value }
}

const sum = ({ left, right, value }: Tree): number => (left === null ? value : ((Math.imul(sum(left), 31) ^ sum(right)) + value) | 0)

export const trees = (seed: number, depth: number, rounds: number) => {
  const kept = grow(depth, seed)
  let total = 0
  for (let r = 0; r < rounds; r++) total = (Math.imul(total, 33) + sum(grow(depth, (seed + r) | 0))) | 0
  return total ^ sum(kept)
}
