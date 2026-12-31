import jobs.Mix

class MixTest extends munit.FunSuite:
  test("gives the known answers"):
    assertEquals(Mix.run(1, 50), 0x18d7f22c)
    assertEquals(Mix.run(9, 50), 0xa3033a3c)
    assertEquals(Mix.run(2026, 50), 0x8ba33c0d)
