import jobs.Bigint

class BigintTest extends munit.FunSuite:
  test("gives the known answers"):
    assertEquals(Bigint.run(1, 5, 2), 0xb8b10f3d)
    assertEquals(Bigint.run(9, 5, 2), 0x0821646c)
    assertEquals(Bigint.run(2026, 5, 2), 0x9079bbb2)
