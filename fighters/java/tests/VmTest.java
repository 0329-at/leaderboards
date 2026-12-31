package tests;

import static org.junit.jupiter.api.Assertions.assertEquals;

import jobs.Vm;
import org.junit.jupiter.api.Test;

class VmTest {
    @Test
    void givesTheKnownAnswers() {
        assertEquals(0xdda98940, Vm.run(1, 50));
        assertEquals(0x7d1037e7, Vm.run(9, 50));
        assertEquals(0x65ab6881, Vm.run(2026, 50));
    }
}
