module DigestTest

open Xunit

[<Theory>]
[<InlineData(1u, 100, 3, 0x096af1d8u)>]
[<InlineData(9u, 100, 3, 0x26031f4cu)>]
[<InlineData(2026u, 100, 3, 0xe3742221u)>]
let ``gives the known answers`` seed n rounds answer =
    Assert.Equal(answer, Digest.run seed n rounds)
