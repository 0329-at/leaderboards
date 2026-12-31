import std/[lists, options, tables]
import kit

type
  Entry = tuple[key, value: uint32]
  Cache = object
    room: int
    entries: Table[uint32, DoublyLinkedNode[Entry]]
    recent: DoublyLinkedList[Entry]

func get(cache: var Cache, key: uint32): Option[uint32] =
  cache.entries.withValue(key, node):
    cache.recent.remove node[]
    cache.recent.add node[]
    return some node.value.value

func put(cache: var Cache, key, value: uint32) =
  if cache.entries.len == cache.room:
    let oldest = cache.recent.head
    cache.entries.del oldest.value.key
    cache.recent.remove oldest
  let node = newDoublyLinkedNode (key, value)
  cache.entries[key] = node
  cache.recent.add node

func run*(seed, room, steps: uint32): uint32 =
  var dice = Dice(x: seed)
  var cache = Cache(room: int room)
  for _ in 1 .. steps:
    let
      x = dice.roll
      key = x shr 8 mod (room * 2)
      value = cache.get key
    if value.isNone:
      cache.put(key, x)
    result = fold(result, value.get(1))
