import jobs.Markdown

class MarkdownTest extends munit.FunSuite:
  test("gives the known answers"):
    assertEquals(Markdown.run(1, 40), 0xadd0e289)
    assertEquals(Markdown.run(9, 40), 0xcea4829b)
    assertEquals(Markdown.run(2026, 40), 0x2030048c)
