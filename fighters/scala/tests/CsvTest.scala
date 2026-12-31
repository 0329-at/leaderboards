import jobs.Csv

class CsvTest extends munit.FunSuite:
  test("gives the known answers"):
    assertEquals(Csv.run(1, 20), 0x1ab336bb)
    assertEquals(Csv.run(9, 20), 0x0bbafe57)
    assertEquals(Csv.run(2026, 20), 0x17b9509d)
