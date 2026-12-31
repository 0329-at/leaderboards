import jobs.Base64s

class Base64sTest extends munit.FunSuite:
  test("gives the known answers"):
    assertEquals(Base64s.run(1, 100), 0x591991d7)
    assertEquals(Base64s.run(9, 100), 0xf282c169)
    assertEquals(Base64s.run(2026, 100), 0x0cf7e580)
