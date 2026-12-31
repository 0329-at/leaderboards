namespace Arena.Tests;

public class Base64Test
{
    [Theory]
    [InlineData(1, 100, 0x591991d7)]
    [InlineData(9, 100, 0xf282c169)]
    [InlineData(2026, 100, 0x0cf7e580)]
    public void GivesTheKnownAnswers(uint seed, int n, uint answer) => Assert.Equal(answer, Base64.Run(seed, n));
}
