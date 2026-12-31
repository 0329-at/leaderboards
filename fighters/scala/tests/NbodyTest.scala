import jobs.Nbody

class NbodyTest extends munit.FunSuite:
  test("gives the known answers"):
    assert((Nbody.run(1, 10) - 0x00347cb1).abs <= 1)
    assert((Nbody.run(9, 10) - 0x0034cda5).abs <= 1)
    assert((Nbody.run(2026, 10) - 0x0037d10c).abs <= 1)
