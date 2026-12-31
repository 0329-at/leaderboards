module SortTest

open Xunit

[<Theory>]
[<InlineData(1u, 100, 0x4469fb69u)>]
[<InlineData(9u, 100, 0xf1ab87d8u)>]
[<InlineData(2026u, 100, 0xd0eca2f6u)>]
let ``gives the known answers`` seed n answer = Assert.Equal(answer, Sort.run seed n)
