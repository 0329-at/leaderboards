import jobs.Regex

class RegexTest extends munit.FunSuite:
  test("gives the known answers"):
    assertEquals(Regex.run(1, 50), 0x87205c18)
    assertEquals(Regex.run(9, 50), 0x6b5d1a4e)
    assertEquals(Regex.run(2026, 50), 0x09eb6b7f)
