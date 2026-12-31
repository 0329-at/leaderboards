namespace Arena.Tests;

public class BigintTest
{
    [Theory]
    [InlineData(1, 5, 2, 0xb8b10f3d)]
    [InlineData(9, 5, 2, 0x0821646c)]
    [InlineData(2026, 5, 2, 0x9079bbb2)]
    public void GivesTheKnownAnswers(uint seed, int n, int rounds, uint answer) => Assert.Equal(answer, Bigint.Run(seed, n, rounds));
}
