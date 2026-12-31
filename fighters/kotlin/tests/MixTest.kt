import kotlin.test.Test
import kotlin.test.assertEquals

class MixTest {
    @Test
    fun givesTheKnownAnswers() {
        assertEquals(0x18d7f22cu, mix(1u, 50))
        assertEquals(0xa3033a3cu, mix(9u, 50))
        assertEquals(0x8ba33c0du, mix(2026u, 50))
    }
}
