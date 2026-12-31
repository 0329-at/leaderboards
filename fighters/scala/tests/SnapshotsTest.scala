import jobs.Snapshots

class SnapshotsTest extends munit.FunSuite:
  test("gives the known answers"):
    assertEquals(Snapshots.run(1, 50), 0xe171b969)
    assertEquals(Snapshots.run(9, 50), 0x099ec980)
    assertEquals(Snapshots.run(2026, 50), 0x1c7081bd)
