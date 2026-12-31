package tests;

import static org.junit.jupiter.api.Assertions.assertEquals;

import jobs.Csv;
import org.junit.jupiter.api.Test;

class CsvTest {
    @Test
    void givesTheKnownAnswers() {
        assertEquals(0x1ab336bb, Csv.run(1, 20));
        assertEquals(0x0bbafe57, Csv.run(9, 20));
        assertEquals(0x17b9509d, Csv.run(2026, 20));
    }
}
