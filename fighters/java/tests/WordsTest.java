package tests;

import static org.junit.jupiter.api.Assertions.assertEquals;

import jobs.Words;
import org.junit.jupiter.api.Test;

class WordsTest {
    @Test
    void givesTheKnownAnswers() {
        assertEquals(0x2cf3dbba, Words.run(1, 100));
        assertEquals(0xb3284208, Words.run(9, 100));
        assertEquals(0xd96834a6, Words.run(2026, 100));
    }
}
