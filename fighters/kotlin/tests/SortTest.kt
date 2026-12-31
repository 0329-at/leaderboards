import kotlin.test.Test
import kotlin.test.assertEquals

class SortTest {
    @Test
    fun givesTheKnownAnswers() {
        assertEquals(0x4469fb69u, sort(1u, 100))
        assertEquals(0xf1ab87d8u, sort(9u, 100))
        assertEquals(0xd0eca2f6u, sort(2026u, 100))
    }
}
