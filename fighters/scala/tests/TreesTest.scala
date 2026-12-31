import jobs.Trees

class TreesTest extends munit.FunSuite:
  test("gives the known answers"):
    assertEquals(Trees.run(1, 4, 2), 0x1675ebf7)
    assertEquals(Trees.run(9, 4, 2), 0x176ad8af)
    assertEquals(Trees.run(2026, 4, 2), 0xa72148fc)
