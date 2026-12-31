///|
let endings : FixedArray[String] = ["com", "org", "net"]

///|
fn letter(d : Dice, n : UInt32) -> String {
  Array::makei(n.reinterpret_as_int(), _ => {
    let kind = d.roll() >> 30
    let mut piece = d.word()
    if kind is (0 | 2) {
      piece = "\{piece}\{(d.roll() >> 20) & 255}"
    }
    if kind < 3 {
      let host = d.word()
      let ending = if kind == 2 {
        "xyz"
      } else {
        endings[(d.roll() % 3).reinterpret_as_int()]
      }
      piece = "\{piece}@\{host}.\{ending}"
    }
    piece
  }).join(" ")
}

///|
pub fn regex(seed : UInt32, n : UInt32) -> UInt32 {
  let address = re"[a-z]+[0-9]+@[a-z]+\.(com|org|net)"
  let text = letter({ x: seed, }, n)
  let mut total = 0U
  for found in address.find(text) {
    let end = text.length() - found.after().length()
    total = total * 31 + end.reinterpret_as_uint()
  }
  total
}
