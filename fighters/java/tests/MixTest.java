package tests;

import static org.junit.jupiter.api.Assertions.assertEquals;

import jobs.Mix;
import org.junit.jupiter.api.Test;

class MixTest {
    @Test
    void givesTheKnownAnswers() {
        assertEquals(0x18d7f22c, Mix.run(1, 50));
        assertEquals(0xa3033a3c, Mix.run(9, 50));
        assertEquals(0x8ba33c0d, Mix.run(2026, 50));
    }
}
