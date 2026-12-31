namespace Arena.Tests;

public class DatesTest
{
    [Theory]
    [InlineData(1, 20, 0xcf77366d)]
    [InlineData(9, 20, 0x10e41e19)]
    [InlineData(2026, 20, 0x02a64521)]
    public void GivesTheKnownAnswers(uint seed, int n, uint answer) => Assert.Equal(answer, Dates.Run(seed, n));
}
