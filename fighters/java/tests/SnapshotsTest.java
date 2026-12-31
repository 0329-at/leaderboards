package tests;

import static org.junit.jupiter.api.Assertions.assertEquals;

import jobs.Snapshots;
import org.junit.jupiter.api.Test;

class SnapshotsTest {
    @Test
    void givesTheKnownAnswers() {
        assertEquals(0xe171b969, Snapshots.run(1, 50));
        assertEquals(0x099ec980, Snapshots.run(9, 50));
        assertEquals(0x1c7081bd, Snapshots.run(2026, 50));
    }
}
