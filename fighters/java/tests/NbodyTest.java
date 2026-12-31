package tests;

import static org.junit.jupiter.api.Assertions.assertTrue;

import jobs.Nbody;
import org.junit.jupiter.api.Test;

class NbodyTest {
    @Test
    void givesTheKnownAnswers() {
        assertTrue(Math.abs(Nbody.run(1, 10) - 0x00347cb1) <= 1);
        assertTrue(Math.abs(Nbody.run(9, 10) - 0x0034cda5) <= 1);
        assertTrue(Math.abs(Nbody.run(2026, 10) - 0x0037d10c) <= 1);
    }
}
