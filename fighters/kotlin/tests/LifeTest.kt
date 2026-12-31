import kotlin.test.Test
import kotlin.test.assertEquals

class LifeTest {
    @Test
    fun givesTheKnownAnswers() {
        assertEquals(0x63ecb126u, life(1u, 16, 4))
        assertEquals(0x0d6b5febu, life(9u, 16, 4))
        assertEquals(0xcf00c721u, life(2026u, 16, 4))
    }
}
