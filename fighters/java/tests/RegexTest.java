package tests;

import static org.junit.jupiter.api.Assertions.assertEquals;

import jobs.Regex;
import org.junit.jupiter.api.Test;

class RegexTest {
    @Test
    void givesTheKnownAnswers() {
        assertEquals(0x87205c18, Regex.run(1, 50));
        assertEquals(0x6b5d1a4e, Regex.run(9, 50));
        assertEquals(0x09eb6b7f, Regex.run(2026, 50));
    }
}
