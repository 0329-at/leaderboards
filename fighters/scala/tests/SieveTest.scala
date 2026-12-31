import jobs.Sieve

class SieveTest extends munit.FunSuite:
  test("gives the known answers"):
    assertEquals(Sieve.run(1, 1000), 0x0e64703d)
    assertEquals(Sieve.run(9, 1000), 0xbe299b54)
    assertEquals(Sieve.run(2026, 1000), 0x6be20e43)
