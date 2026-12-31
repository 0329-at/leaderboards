import jobs.Matrix

class MatrixTest extends munit.FunSuite:
  test("gives the known answers"):
    assertEquals(Matrix.run(1, 8), 0x1937b450)
    assertEquals(Matrix.run(9, 8), 0x3716b440)
    assertEquals(Matrix.run(2026, 8), 0x26c7cb53)
