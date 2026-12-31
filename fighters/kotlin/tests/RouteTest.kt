import kotlin.test.Test
import kotlin.test.assertEquals

class RouteTest {
    @Test
    fun givesTheKnownAnswers() {
        assertEquals(0x0121baa8u, route(1u, 50))
        assertEquals(0x40d3c8e8u, route(9u, 50))
        assertEquals(0x5f766293u, route(2026u, 50))
    }
}
