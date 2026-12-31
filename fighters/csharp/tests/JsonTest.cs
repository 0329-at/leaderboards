namespace Arena.Tests;

public class JsonTest
{
    [Theory]
    [InlineData(1, 20, 0xf791ede3)]
    [InlineData(9, 20, 0x3b2fa895)]
    [InlineData(2026, 20, 0x23ed4cba)]
    public void GivesTheKnownAnswers(uint seed, int n, uint answer) => Assert.Equal(answer, Json.Run(seed, n));
}
