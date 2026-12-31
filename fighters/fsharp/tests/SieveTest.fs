module SieveTest

open Xunit

[<Theory>]
[<InlineData(1u, 1000, 0x0e64703du)>]
[<InlineData(9u, 1000, 0xbe299b54u)>]
[<InlineData(2026u, 1000, 0x6be20e43u)>]
let ``gives the known answers`` seed n answer = Assert.Equal(answer, Sieve.run seed n)
