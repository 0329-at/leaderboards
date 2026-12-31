package tests;

import static org.junit.jupiter.api.Assertions.assertEquals;

import jobs.Json;
import org.junit.jupiter.api.Test;

class JsonTest {
    @Test
    void givesTheKnownAnswers() {
        assertEquals(0xf791ede3, Json.run(1, 20));
        assertEquals(0x3b2fa895, Json.run(9, 20));
        assertEquals(0x23ed4cba, Json.run(2026, 20));
    }
}
