import kotlin.test.Test
import kotlin.test.assertEquals

class WordsTest {
    @Test
    fun givesTheKnownAnswers() {
        assertEquals(0x2cf3dbbau, words(1u, 100))
        assertEquals(0xb3284208u, words(9u, 100))
        assertEquals(0xd96834a6u, words(2026u, 100))
    }
}
