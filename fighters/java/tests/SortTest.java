package tests;

import static org.junit.jupiter.api.Assertions.assertEquals;

import jobs.Sort;
import org.junit.jupiter.api.Test;

class SortTest {
    @Test
    void givesTheKnownAnswers() {
        assertEquals(0x4469fb69, Sort.run(1, 100));
        assertEquals(0xf1ab87d8, Sort.run(9, 100));
        assertEquals(0xd0eca2f6, Sort.run(2026, 100));
    }
}
