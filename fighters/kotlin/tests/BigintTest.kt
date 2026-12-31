import kotlin.test.Test
import kotlin.test.assertEquals

class BigintTest {
    @Test
    fun givesTheKnownAnswers() {
        assertEquals(0xb8b10f3du, bigint(1u, 5, 2))
        assertEquals(0x0821646cu, bigint(9u, 5, 2))
        assertEquals(0x9079bbb2u, bigint(2026u, 5, 2))
    }
}
