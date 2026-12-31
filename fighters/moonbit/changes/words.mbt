///|
pub fn words(seed : UInt32, n : UInt32) -> UInt32 {
  let d = Dice::{ x: seed, }
  let counts : Map[String, UInt32] = Map([])
  for _ in 0U..<n {
    counts.update_or_default(d.word(), 1, count => count + 1)
  }
  let ranked = counts.to_array()
  ranked.sort_by_key(entry => (@cmp.Reverse(entry.1), entry.0))
  let mut total = 0U
  for entry in ranked.iter().take(10) {
    let (word, count) = entry
    total = total * 31 + fnv_text(word) + count
  }
  total
}
