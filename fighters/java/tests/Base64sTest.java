package tests;

import static org.junit.jupiter.api.Assertions.assertEquals;

import jobs.Base64s;
import org.junit.jupiter.api.Test;

class Base64sTest {
    @Test
    void givesTheKnownAnswers() {
        assertEquals(0x591991d7, Base64s.run(1, 100));
        assertEquals(0xf282c169, Base64s.run(9, 100));
        assertEquals(0x0cf7e580, Base64s.run(2026, 100));
    }
}
