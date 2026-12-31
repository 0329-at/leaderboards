module NbodyTest

open Xunit

[<Theory>]
[<InlineData(1u, 10, 0x00347cb1u)>]
[<InlineData(9u, 10, 0x0034cda5u)>]
[<InlineData(2026u, 10, 0x0037d10cu)>]
let ``gives the known answers`` seed steps answer =
    Assert.InRange(Nbody.run seed steps, answer - 1u, answer + 1u)
