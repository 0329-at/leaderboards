package tests;

import static org.junit.jupiter.api.Assertions.assertEquals;

import jobs.Markdown;
import org.junit.jupiter.api.Test;

class MarkdownTest {
    @Test
    void givesTheKnownAnswers() {
        assertEquals(0xadd0e289, Markdown.run(1, 40));
        assertEquals(0xcea4829b, Markdown.run(9, 40));
        assertEquals(0x2030048c, Markdown.run(2026, 40));
    }
}
