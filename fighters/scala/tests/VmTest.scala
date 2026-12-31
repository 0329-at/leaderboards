import jobs.Vm

class VmTest extends munit.FunSuite:
  test("gives the known answers"):
    assertEquals(Vm.run(1, 50), 0xdda98940)
    assertEquals(Vm.run(9, 50), 0x7d1037e7)
    assertEquals(Vm.run(2026, 50), 0x65ab6881)
