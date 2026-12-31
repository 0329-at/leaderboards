package tests;

import static org.junit.jupiter.api.Assertions.assertEquals;

import jobs.Dates;
import org.junit.jupiter.api.Test;

class DatesTest {
    @Test
    void givesTheKnownAnswers() {
        assertEquals(0xcf77366d, Dates.run(1, 20));
        assertEquals(0x10e41e19, Dates.run(9, 20));
        assertEquals(0x02a64521, Dates.run(2026, 20));
    }
}
