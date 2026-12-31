namespace Arena.Tests;

public class MarkdownTest
{
    [Theory]
    [InlineData(1, 40, 0xadd0e289)]
    [InlineData(9, 40, 0xcea4829b)]
    [InlineData(2026, 40, 0x2030048c)]
    public void GivesTheKnownAnswers(uint seed, int n, uint answer) => Assert.Equal(answer, Markdown.Run(seed, n));
}
