using System.Buffers.Binary;
using System.Security.Cryptography;

namespace Arena;

public static class Digest
{
    public static uint Run(uint seed, int n, int rounds)
    {
        var data = SHA256.HashData(new Dice(seed).Bytes(n));
        for (var r = 0; r < rounds; r++) data = SHA256.HashData(data);
        return BinaryPrimitives.ReadUInt32BigEndian(data);
    }
}
