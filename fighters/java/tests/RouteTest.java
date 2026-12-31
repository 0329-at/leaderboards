package tests;

import static org.junit.jupiter.api.Assertions.assertEquals;

import jobs.Route;
import org.junit.jupiter.api.Test;

class RouteTest {
    @Test
    void givesTheKnownAnswers() {
        assertEquals(0x0121baa8, Route.run(1, 50));
        assertEquals(0x40d3c8e8, Route.run(9, 50));
        assertEquals(0x5f766293, Route.run(2026, 50));
    }
}
