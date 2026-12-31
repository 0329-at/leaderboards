import kotlin.test.Test
import kotlin.test.assertEquals

class Base64Test {
    @Test
    fun givesTheKnownAnswers() {
        assertEquals(0x591991d7u, base64(1u, 100))
        assertEquals(0xf282c169u, base64(9u, 100))
        assertEquals(0x0cf7e580u, base64(2026u, 100))
    }
}
