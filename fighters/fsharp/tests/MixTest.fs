module MixTest

open Xunit

[<Theory>]
[<InlineData(1u, 50, 0x18d7f22cu)>]
[<InlineData(9u, 50, 0xa3033a3cu)>]
[<InlineData(2026u, 50, 0x8ba33c0du)>]
let ``gives the known answers`` seed steps answer =
    Assert.Equal(answer, Mix.run seed steps)
