namespace Arena.Tests;

public class MixTest
{
    [Theory]
    [InlineData(1, 50, 0x18d7f22c)]
    [InlineData(9, 50, 0xa3033a3c)]
    [InlineData(2026, 50, 0x8ba33c0d)]
    public void GivesTheKnownAnswers(uint seed, int n, uint answer) => Assert.Equal(answer, Mix.Run(seed, n));
}
