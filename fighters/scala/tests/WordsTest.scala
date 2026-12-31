import jobs.Words

class WordsTest extends munit.FunSuite:
  test("gives the known answers"):
    assertEquals(Words.run(1, 100), 0x2cf3dbba)
    assertEquals(Words.run(9, 100), 0xb3284208)
    assertEquals(Words.run(2026, 100), 0xd96834a6)
