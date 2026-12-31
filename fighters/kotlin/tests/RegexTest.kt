import kotlin.test.Test
import kotlin.test.assertEquals

class RegexTest {
    @Test
    fun givesTheKnownAnswers() {
        assertEquals(0x87205c18u, regex(1u, 50))
        assertEquals(0x6b5d1a4eu, regex(9u, 50))
        assertEquals(0x09eb6b7fu, regex(2026u, 50))
    }
}
