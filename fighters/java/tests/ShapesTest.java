package tests;

import static org.junit.jupiter.api.Assertions.assertEquals;

import jobs.Shapes;
import org.junit.jupiter.api.Test;

class ShapesTest {
    @Test
    void givesTheKnownAnswers() {
        assertEquals(0xe1c9c808, Shapes.run(1, 2000));
        assertEquals(0xf7de4a34, Shapes.run(9, 2000));
        assertEquals(0x76c67dff, Shapes.run(2026, 2000));
    }
}
