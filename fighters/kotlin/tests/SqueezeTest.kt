import kotlin.test.Test
import kotlin.test.assertEquals

class SqueezeTest {
    @Test
    fun givesTheKnownAnswers() {
        assertEquals(0x49bb9b88u, squeeze(1u, 200))
        assertEquals(0x5bc7375au, squeeze(9u, 200))
        assertEquals(0x42df79bau, squeeze(2026u, 200))
    }
}
