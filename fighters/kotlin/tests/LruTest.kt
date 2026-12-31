import kotlin.test.Test
import kotlin.test.assertEquals

class LruTest {
    @Test
    fun givesTheKnownAnswers() {
        assertEquals(0xf352ff62u, lru(1u, 10, 200))
        assertEquals(0x8b90ff8eu, lru(9u, 10, 200))
        assertEquals(0x72c6d165u, lru(2026u, 10, 200))
    }
}
