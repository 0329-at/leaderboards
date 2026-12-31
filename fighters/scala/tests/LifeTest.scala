import jobs.Life

class LifeTest extends munit.FunSuite:
  test("gives the known answers"):
    assertEquals(Life.run(1, 16, 4), 0x63ecb126)
    assertEquals(Life.run(9, 16, 4), 0x0d6b5feb)
    assertEquals(Life.run(2026, 16, 4), 0xcf00c721)
