import { Dice } from './kit.ts'

interface Node {
  key: number
  left: Node | null
  right: Node | null
}

/** Returns a new tree and leaves the old one as it was. */
const insert = (node: Node | null, key: number): Node => {
  if (!node) return { key, left: null, right: null }
  if (key < node.key) return { key: node.key, left: insert(node.left, key), right: node.right }
  if (key > node.key) return { key: node.key, left: node.left, right: insert(node.right, key) }
  return node
}

export const snapshots = (seed: number, n: number) => {
  const dice = new Dice(seed)
  const versions: Node[] = []
  let tree: Node | null = null
  for (let i = 0; i < n; i++) {
    tree = insert(tree, dice.roll() >>> 12)
    versions.push(tree)
  }
  let total = 0
  for (let i = 0; i < n; i++) {
    let node: Node | null = versions[(dice.roll() >>> 0) % n]
    const key = dice.roll() >>> 12
    let last = 0
    while (node && last !== key) {
      last = node.key
      node = key < last ? node.left : node.right
    }
    total = (Math.imul(total, 31) + last) | 0
  }
  return total
}
