namespace Arena.Tests;

public class CsvTest
{
    [Theory]
    [InlineData(1, 20, 0x1ab336bb)]
    [InlineData(9, 20, 0x0bbafe57)]
    [InlineData(2026, 20, 0x17b9509d)]
    public void GivesTheKnownAnswers(uint seed, int n, uint answer) => Assert.Equal(answer, Csv.Run(seed, n));
}
