import kotlin.test.Test
import kotlin.test.assertEquals

class TreesTest {
    @Test
    fun givesTheKnownAnswers() {
        assertEquals(0x1675ebf7u, trees(1u, 4, 2))
        assertEquals(0x176ad8afu, trees(9u, 4, 2))
        assertEquals(0xa72148fcu, trees(2026u, 4, 2))
    }
}
