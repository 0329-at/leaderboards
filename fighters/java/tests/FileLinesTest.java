package tests;

import static org.junit.jupiter.api.Assertions.assertEquals;

import jobs.FileLines;
import org.junit.jupiter.api.Test;

class FileLinesTest {
    @Test
    void givesTheKnownAnswers() {
        assertEquals(0x8540c784, FileLines.run(1, 20));
        assertEquals(0x49280aa7, FileLines.run(9, 20));
        assertEquals(0xf8275eee, FileLines.run(2026, 20));
    }
}
