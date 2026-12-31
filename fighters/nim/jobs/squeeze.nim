import std/heapqueue
import kit

type
  Node {.acyclic.} = ref object
    count, id: uint32
    left, right: Node
  Codes = array[256, tuple[bits, size: uint32]]

func `<`(a, b: Node): bool = (a.count, a.id) < (b.count, b.id)

func plant(data: seq[byte]): Node =
  var counts: array[256, uint32]
  for b in data:
    inc counts[b]
  var open: HeapQueue[Node]
  for id, count in counts:
    if count > 0:
      open.push Node(count: count, id: uint32 id)
  var id = 256'u32
  while true:
    result = open.pop
    if open.len == 0:
      break
    let right = open.pop
    open.push Node(count: result.count + right.count, id: id, left: result, right: right)
    inc id

func fill(codes: var Codes, node: Node, bits, size: uint32) =
  if node.left == nil:
    codes[node.id] = (bits, size)
  else:
    codes.fill(node.left, bits shl 1, size + 1)
    codes.fill(node.right, bits shl 1 or 1, size + 1)

func pack(data: seq[byte], codes: Codes): tuple[bytes: seq[byte], total: uint32] =
  var hold, held = 0'u32
  for b in data:
    let (bits, size) = codes[b]
    hold = hold shl size or bits
    held += size
    result.total += size
    while held >= 8:
      held -= 8
      result.bytes.add byte(hold shr held and 255)
  if held > 0:
    result.bytes.add byte(hold shl (8 - held) and 255)

func unpack(packed: seq[byte], total: uint32, tree: Node): seq[byte] =
  var node {.cursor.} = tree
  for i in 0 ..< total:
    if node.left != nil:
      node = if (packed[i shr 3] shr (7 - (i and 7)) and 1) == 1: node.right else: node.left
    if node.left == nil:
      result.add byte node.id
      node = tree

func run*(seed, n: uint32): uint32 =
  var dice = Dice(x: seed)
  var data: seq[byte]
  for _ in 1 .. n:
    data.add byte((dice.roll and dice.roll) shr 28)
  let tree = plant data
  var codes: Codes
  codes.fill(tree, 0, 0)
  let (packed, total) = pack(data, codes)
  if unpack(packed, total, tree) == data: fnv(packed) xor total else: 0
