import jobs.Squeeze

class SqueezeTest extends munit.FunSuite:
  test("gives the known answers"):
    assertEquals(Squeeze.run(1, 200), 0x49bb9b88)
    assertEquals(Squeeze.run(9, 200), 0x5bc7375a)
    assertEquals(Squeeze.run(2026, 200), 0x42df79ba)
