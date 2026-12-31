import jobs.Sort

class SortTest extends munit.FunSuite:
  test("gives the known answers"):
    assertEquals(Sort.run(1, 100), 0x4469fb69)
    assertEquals(Sort.run(9, 100), 0xf1ab87d8)
    assertEquals(Sort.run(2026, 100), 0xd0eca2f6)
