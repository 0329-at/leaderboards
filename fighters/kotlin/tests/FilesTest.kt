import kotlin.test.Test
import kotlin.test.assertEquals

class FilesTest {
    @Test
    fun givesTheKnownAnswers() {
        assertEquals(0x8540c784u, files(1u, 20))
        assertEquals(0x49280aa7u, files(9u, 20))
        assertEquals(0xf8275eeeu, files(2026u, 20))
    }
}
