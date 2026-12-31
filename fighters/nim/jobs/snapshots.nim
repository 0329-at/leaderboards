import kit

type Node {.acyclic.} = ref object
  key: uint32
  left, right: Node

func insert(node: Node, key: uint32): Node =
  ## Returns a new tree and leaves the old one as it was.
  if node == nil: Node(key: key)
  elif key < node.key: Node(key: node.key, left: node.left.insert key, right: node.right)
  elif key > node.key: Node(key: node.key, left: node.left, right: node.right.insert key)
  else: node

func run*(seed, n: uint32): uint32 =
  var dice = Dice(x: seed)
  var versions: seq[Node]
  var tree: Node
  for _ in 1 .. n:
    tree = tree.insert dice.roll shr 12
    versions.add tree
  for _ in 1 .. n:
    var node {.cursor.} = versions[dice.roll mod n]
    let key = dice.roll shr 12
    var last = 0'u32
    while node != nil and last != key:
      last = node.key
      node = if key < last: node.left else: node.right
    result = fold(result, last)
