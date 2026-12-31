package tests;

import static org.junit.jupiter.api.Assertions.assertEquals;

import jobs.Squeeze;
import org.junit.jupiter.api.Test;

class SqueezeTest {
    @Test
    void givesTheKnownAnswers() {
        assertEquals(0x49bb9b88, Squeeze.run(1, 200));
        assertEquals(0x5bc7375a, Squeeze.run(9, 200));
        assertEquals(0x42df79ba, Squeeze.run(2026, 200));
    }
}
