import kotlin.test.Test
import kotlin.test.assertEquals

class SnapshotsTest {
    @Test
    fun givesTheKnownAnswers() {
        assertEquals(0xe171b969u, snapshots(1u, 50))
        assertEquals(0x099ec980u, snapshots(9u, 50))
        assertEquals(0x1c7081bdu, snapshots(2026u, 50))
    }
}
