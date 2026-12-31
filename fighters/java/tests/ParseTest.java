package tests;

import static org.junit.jupiter.api.Assertions.assertEquals;

import jobs.Parse;
import org.junit.jupiter.api.Test;

class ParseTest {
    @Test
    void givesTheKnownAnswers() {
        assertEquals(0x918887bd, Parse.run(1, 50, 2));
        assertEquals(0x2f8d9551, Parse.run(9, 50, 2));
        assertEquals(0x8cbe556f, Parse.run(2026, 50, 2));
    }
}
