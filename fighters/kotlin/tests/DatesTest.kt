import kotlin.test.Test
import kotlin.test.assertEquals

class DatesTest {
    @Test
    fun givesTheKnownAnswers() {
        assertEquals(0xcf77366du, dates(1u, 20))
        assertEquals(0x10e41e19u, dates(9u, 20))
        assertEquals(0x02a64521u, dates(2026u, 20))
    }
}
