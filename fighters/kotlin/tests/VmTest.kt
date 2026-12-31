import kotlin.test.Test
import kotlin.test.assertEquals

class VmTest {
    @Test
    fun givesTheKnownAnswers() {
        assertEquals(0xdda98940u, vm(1u, 50))
        assertEquals(0x7d1037e7u, vm(9u, 50))
        assertEquals(0x65ab6881u, vm(2026u, 50))
    }
}
