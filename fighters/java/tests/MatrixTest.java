package tests;

import static org.junit.jupiter.api.Assertions.assertEquals;

import jobs.Matrix;
import org.junit.jupiter.api.Test;

class MatrixTest {
    @Test
    void givesTheKnownAnswers() {
        assertEquals(0x1937b450, Matrix.run(1, 8));
        assertEquals(0x3716b440, Matrix.run(9, 8));
        assertEquals(0x26c7cb53, Matrix.run(2026, 8));
    }
}
