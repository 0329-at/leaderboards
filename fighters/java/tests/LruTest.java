package tests;

import static org.junit.jupiter.api.Assertions.assertEquals;

import jobs.Lru;
import org.junit.jupiter.api.Test;

class LruTest {
    @Test
    void givesTheKnownAnswers() {
        assertEquals(0xf352ff62, Lru.run(1, 10, 200));
        assertEquals(0x8b90ff8e, Lru.run(9, 10, 200));
        assertEquals(0x72c6d165, Lru.run(2026, 10, 200));
    }
}
