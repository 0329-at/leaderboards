import jobs.Shapes

class ShapesTest extends munit.FunSuite:
  test("gives the known answers"):
    assertEquals(Shapes.run(1, 2000), 0xe1c9c808)
    assertEquals(Shapes.run(9, 2000), 0xf7de4a34)
    assertEquals(Shapes.run(2026, 2000), 0x76c67dff)
