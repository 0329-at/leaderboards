import kotlin.test.Test
import kotlin.test.assertEquals

class SieveTest {
    @Test
    fun givesTheKnownAnswers() {
        assertEquals(0x0e64703du, sieve(1u, 1000))
        assertEquals(0xbe299b54u, sieve(9u, 1000))
        assertEquals(0x6be20e43u, sieve(2026u, 1000))
    }
}
