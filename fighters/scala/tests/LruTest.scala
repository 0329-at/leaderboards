import jobs.Lru

class LruTest extends munit.FunSuite:
  test("gives the known answers"):
    assertEquals(Lru.run(1, 10, 200), 0xf352ff62)
    assertEquals(Lru.run(9, 10, 200), 0x8b90ff8e)
    assertEquals(Lru.run(2026, 10, 200), 0x72c6d165)
