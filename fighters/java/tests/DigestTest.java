package tests;

import static org.junit.jupiter.api.Assertions.assertEquals;

import jobs.Digest;
import org.junit.jupiter.api.Test;

class DigestTest {
    @Test
    void givesTheKnownAnswers() {
        assertEquals(0x096af1d8, Digest.run(1, 100, 3));
        assertEquals(0x26031f4c, Digest.run(9, 100, 3));
        assertEquals(0xe3742221, Digest.run(2026, 100, 3));
    }
}
