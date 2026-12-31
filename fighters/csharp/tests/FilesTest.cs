namespace Arena.Tests;

public class FilesTest
{
    [Theory]
    [InlineData(1, 20, 0x8540c784)]
    [InlineData(9, 20, 0x49280aa7)]
    [InlineData(2026, 20, 0xf8275eee)]
    public void GivesTheKnownAnswers(uint seed, int n, uint answer) => Assert.Equal(answer, Files.Run(seed, n));
}
