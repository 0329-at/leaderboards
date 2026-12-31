import jobs.Route

class RouteTest extends munit.FunSuite:
  test("gives the known answers"):
    assertEquals(Route.run(1, 50), 0x0121baa8)
    assertEquals(Route.run(9, 50), 0x40d3c8e8)
    assertEquals(Route.run(2026, 50), 0x5f766293)
