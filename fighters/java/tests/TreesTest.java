package tests;

import static org.junit.jupiter.api.Assertions.assertEquals;

import jobs.Trees;
import org.junit.jupiter.api.Test;

class TreesTest {
    @Test
    void givesTheKnownAnswers() {
        assertEquals(0x1675ebf7, Trees.run(1, 4, 2));
        assertEquals(0x176ad8af, Trees.run(9, 4, 2));
        assertEquals(0xa72148fc, Trees.run(2026, 4, 2));
    }
}
