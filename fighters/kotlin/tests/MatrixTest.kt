import kotlin.test.Test
import kotlin.test.assertEquals

class MatrixTest {
    @Test
    fun givesTheKnownAnswers() {
        assertEquals(0x1937b450u, matrix(1u, 8))
        assertEquals(0x3716b440u, matrix(9u, 8))
        assertEquals(0x26c7cb53u, matrix(2026u, 8))
    }
}
