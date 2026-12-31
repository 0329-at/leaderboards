namespace Arena.Tests;

public class SqueezeTest
{
    [Theory]
    [InlineData(1, 200, 0x49bb9b88)]
    [InlineData(9, 200, 0x5bc7375a)]
    [InlineData(2026, 200, 0x42df79ba)]
    public void GivesTheKnownAnswers(uint seed, int n, uint answer) => Assert.Equal(answer, Squeeze.Run(seed, n));
}
