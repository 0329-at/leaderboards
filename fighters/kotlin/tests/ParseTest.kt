import kotlin.test.Test
import kotlin.test.assertEquals

class ParseTest {
    @Test
    fun givesTheKnownAnswers() {
        assertEquals(0x918887bdu, parse(1u, 50, 2))
        assertEquals(0x2f8d9551u, parse(9u, 50, 2))
        assertEquals(0x8cbe556fu, parse(2026u, 50, 2))
    }
}
