import jobs.FileLines

class FileLinesTest extends munit.FunSuite:
  test("gives the known answers"):
    assertEquals(FileLines.run(1, 20), 0x8540c784)
    assertEquals(FileLines.run(9, 20), 0x49280aa7)
    assertEquals(FileLines.run(2026, 20), 0xf8275eee)
