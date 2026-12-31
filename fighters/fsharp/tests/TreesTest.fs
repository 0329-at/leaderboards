module TreesTest

open Xunit

[<Theory>]
[<InlineData(1u, 4, 2, 0x1675ebf7u)>]
[<InlineData(9u, 4, 2, 0x176ad8afu)>]
[<InlineData(2026u, 4, 2, 0xa72148fcu)>]
let ``gives the known answers`` seed depth rounds answer =
    Assert.Equal(answer, Trees.run seed depth rounds)
