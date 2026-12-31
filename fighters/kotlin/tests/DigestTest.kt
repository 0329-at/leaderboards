import kotlin.test.Test
import kotlin.test.assertEquals

class DigestTest {
    @Test
    fun givesTheKnownAnswers() {
        assertEquals(0x096af1d8u, digest(1u, 100, 3))
        assertEquals(0x26031f4cu, digest(9u, 100, 3))
        assertEquals(0xe3742221u, digest(2026u, 100, 3))
    }
}
