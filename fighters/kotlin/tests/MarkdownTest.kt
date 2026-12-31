import kotlin.test.Test
import kotlin.test.assertEquals

class MarkdownTest {
    @Test
    fun givesTheKnownAnswers() {
        assertEquals(0xadd0e289u, markdown(1u, 40))
        assertEquals(0xcea4829bu, markdown(9u, 40))
        assertEquals(0x2030048cu, markdown(2026u, 40))
    }
}
