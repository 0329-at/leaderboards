import jobs.Digest

class DigestTest extends munit.FunSuite:
  test("gives the known answers"):
    assertEquals(Digest.run(1, 100, 3), 0x096af1d8)
    assertEquals(Digest.run(9, 100, 3), 0x26031f4c)
    assertEquals(Digest.run(2026, 100, 3), 0xe3742221)
