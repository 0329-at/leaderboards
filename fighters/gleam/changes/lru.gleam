import gleam/dict.{type Dict}
import gleam/int.{bitwise_shift_right as shr}
import jobs/kit

type Entry {
  Entry(value: Int, used: Int, since: Int)
}

/// `uses` says which key was used at what time. Nothing in it is older than `oldest`.
type Cache {
  Cache(
    room: Int,
    time: Int,
    oldest: Int,
    entries: Dict(Int, Entry),
    uses: Dict(Int, Int),
  )
}

fn get(cache: Cache, key: Int, now: Int) -> Result(#(Int, Cache), Nil) {
  case dict.get(cache.entries, key) {
    Ok(Entry(value:, used:, since:)) if now - since < cache.room -> {
      let uses = dict.delete(cache.uses, used)
      Ok(#(value, use_now(Cache(..cache, uses:), key, value, since)))
    }
    _ -> Error(Nil)
  }
}

fn put(cache: Cache, key: Int, value: Int, now: Int) -> Cache {
  let cache = case dict.get(cache.entries, key) {
    Ok(old) ->
      Cache(
        ..cache,
        entries: dict.delete(cache.entries, key),
        uses: dict.delete(cache.uses, old.used),
      )
    Error(Nil) -> cache
  }
  case dict.size(cache.entries) == cache.room {
    True -> use_now(evict(cache), key, value, now)
    False -> use_now(cache, key, value, now)
  }
}

fn use_now(cache: Cache, key: Int, value: Int, since: Int) -> Cache {
  let time = cache.time + 1
  let entries = dict.insert(cache.entries, key, Entry(value, time, since))
  Cache(..cache, time:, entries:, uses: dict.insert(cache.uses, time, key))
}

fn evict(cache: Cache) -> Cache {
  let later = Cache(..cache, oldest: cache.oldest + 1)
  case dict.get(cache.uses, cache.oldest) {
    Ok(key) ->
      Cache(
        ..later,
        entries: dict.delete(cache.entries, key),
        uses: dict.delete(cache.uses, cache.oldest),
      )
    Error(Nil) -> evict(later)
  }
}

pub fn run(seed: Int, room: Int, steps: Int) -> Int {
  let cache = Cache(room, 0, 0, dict.new(), dict.new())
  let #(_, _, total) =
    int.range(0, steps, #(seed, cache, 0), fn(state, now) {
      let #(x, cache, total) = state
      let x = kit.roll(x)
      let key = shr(x, 8) % { room * 2 }
      case get(cache, key, now) {
        Ok(#(value, cache)) -> #(x, cache, kit.fold(total, value))
        Error(Nil) -> #(x, put(cache, key, x, now), kit.fold(total, 1))
      }
    })
  total
}
