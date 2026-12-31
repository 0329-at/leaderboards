import jobs.Dates

class DatesTest extends munit.FunSuite:
  test("gives the known answers"):
    assertEquals(Dates.run(1, 20), 0xcf77366d)
    assertEquals(Dates.run(9, 20), 0x10e41e19)
    assertEquals(Dates.run(2026, 20), 0x02a64521)
