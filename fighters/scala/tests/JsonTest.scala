import jobs.Json

class JsonTest extends munit.FunSuite:
  test("gives the known answers"):
    assertEquals(Json.run(1, 20), 0xf791ede3)
    assertEquals(Json.run(9, 20), 0x3b2fa895)
    assertEquals(Json.run(2026, 20), 0x23ed4cba)
