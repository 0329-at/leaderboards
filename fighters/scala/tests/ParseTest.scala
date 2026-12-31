import jobs.Parse

class ParseTest extends munit.FunSuite:
  test("gives the known answers"):
    assertEquals(Parse.run(1, 50, 2), 0x918887bd)
    assertEquals(Parse.run(9, 50, 2), 0x2f8d9551)
    assertEquals(Parse.run(2026, 50, 2), 0x8cbe556f)
