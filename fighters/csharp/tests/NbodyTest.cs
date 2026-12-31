namespace Arena.Tests;

public class NbodyTest
{
    [Theory]
    [InlineData(1, 10, 0x00347cb1)]
    [InlineData(9, 10, 0x0034cda5)]
    [InlineData(2026, 10, 0x0037d10c)]
    public void GivesTheKnownAnswers(uint seed, int n, uint answer) => Assert.Equal(answer, Nbody.Run(seed, n));
}
