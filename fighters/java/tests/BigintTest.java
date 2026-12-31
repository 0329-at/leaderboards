package tests;

import static org.junit.jupiter.api.Assertions.assertEquals;

import jobs.Bigint;
import org.junit.jupiter.api.Test;

class BigintTest {
    @Test
    void givesTheKnownAnswers() {
        assertEquals(0xb8b10f3d, Bigint.run(1, 5, 2));
        assertEquals(0x0821646c, Bigint.run(9, 5, 2));
        assertEquals(0x9079bbb2, Bigint.run(2026, 5, 2));
    }
}
