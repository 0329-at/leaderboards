import kit

type Node {.acyclic.} = ref object
  left, right: Node
  value: uint32

func make(depth, x: uint32): Node =
  result = Node(value: x)
  if depth > 0:
    result.left = make(depth - 1, next x)
    result.right = make(depth - 1, next(x) + 1)

func sum(node: Node): uint32 =
  if node.left == nil: node.value
  else: (node.left.sum * 31 xor node.right.sum) + node.value

func run*(seed, depth, rounds: uint32): uint32 =
  let kept = make(depth, seed)
  for r in 0 ..< rounds:
    result = result * 33 + make(depth, seed + r).sum
  result = result xor kept.sum
