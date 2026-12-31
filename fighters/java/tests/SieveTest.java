package tests;

import static org.junit.jupiter.api.Assertions.assertEquals;

import jobs.Sieve;
import org.junit.jupiter.api.Test;

class SieveTest {
    @Test
    void givesTheKnownAnswers() {
        assertEquals(0x0e64703d, Sieve.run(1, 1000));
        assertEquals(0xbe299b54, Sieve.run(9, 1000));
        assertEquals(0x6be20e43, Sieve.run(2026, 1000));
    }
}
