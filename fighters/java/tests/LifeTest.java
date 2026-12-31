package tests;

import static org.junit.jupiter.api.Assertions.assertEquals;

import jobs.Life;
import org.junit.jupiter.api.Test;

class LifeTest {
    @Test
    void givesTheKnownAnswers() {
        assertEquals(0x63ecb126, Life.run(1, 16, 4));
        assertEquals(0x0d6b5feb, Life.run(9, 16, 4));
        assertEquals(0xcf00c721, Life.run(2026, 16, 4));
    }
}
