import kotlin.test.Test
import kotlin.test.assertEquals

class JsonTest {
    @Test
    fun givesTheKnownAnswers() {
        assertEquals(0xf791ede3u, json(1u, 20))
        assertEquals(0x3b2fa895u, json(9u, 20))
        assertEquals(0x23ed4cbau, json(2026u, 20))
    }
}
