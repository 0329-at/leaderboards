module LruTest

open Xunit

[<Theory>]
[<InlineData(1u, 10, 200, 0xf352ff62u)>]
[<InlineData(9u, 10, 200, 0x8b90ff8eu)>]
[<InlineData(2026u, 10, 200, 0x72c6d165u)>]
let ``gives the known answers`` seed room steps answer =
    Assert.Equal(answer, Lru.run seed room steps)
