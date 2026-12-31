module WordsTest

open Xunit

[<Theory>]
[<InlineData(1u, 100, 0x2cf3dbbau)>]
[<InlineData(9u, 100, 0xb3284208u)>]
[<InlineData(2026u, 100, 0xd96834a6u)>]
let ``gives the known answers`` seed n answer = Assert.Equal(answer, Words.run seed n)
