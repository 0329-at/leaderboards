namespace Arena.Tests;

public class VmTest
{
    [Theory]
    [InlineData(1, 50, 0xdda98940)]
    [InlineData(9, 50, 0x7d1037e7)]
    [InlineData(2026, 50, 0x65ab6881)]
    public void GivesTheKnownAnswers(uint seed, int n, uint answer) => Assert.Equal(answer, Vm.Run(seed, n));
}
