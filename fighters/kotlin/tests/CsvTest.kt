import kotlin.test.Test
import kotlin.test.assertEquals

class CsvTest {
    @Test
    fun givesTheKnownAnswers() {
        assertEquals(0x1ab336bbu, csv(1u, 20))
        assertEquals(0x0bbafe57u, csv(9u, 20))
        assertEquals(0x17b9509du, csv(2026u, 20))
    }
}
