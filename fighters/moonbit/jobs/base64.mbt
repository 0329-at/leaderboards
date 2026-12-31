///|
pub fn base64(seed : UInt32, n : UInt32) -> UInt32 raise {
  let data = Dice::{ x: seed, }.bytes(n)
  let text = @base64.encode(data)
  guard @base64.decode(text) == data else { fail("not the same bytes") }
  fnv_text(text)
}
