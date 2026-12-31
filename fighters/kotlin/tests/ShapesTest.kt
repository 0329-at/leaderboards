import kotlin.test.Test
import kotlin.test.assertEquals

class ShapesTest {
    @Test
    fun givesTheKnownAnswers() {
        assertEquals(0xe1c9c808u, shapes(1u, 2000))
        assertEquals(0xf7de4a34u, shapes(9u, 2000))
        assertEquals(0x76c67dffu, shapes(2026u, 2000))
    }
}
