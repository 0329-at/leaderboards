import kotlin.test.Test
import kotlin.test.assertEquals

class NbodyTest {
    @Test
    fun givesTheKnownAnswers() {
        assertEquals(0x00347cb1.toDouble(), nbody(1u, 10).toDouble(), 1.0)
        assertEquals(0x0034cda5.toDouble(), nbody(9u, 10).toDouble(), 1.0)
        assertEquals(0x0037d10c.toDouble(), nbody(2026u, 10).toDouble(), 1.0)
    }
}
