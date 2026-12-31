module RegexTest

open Xunit

[<Theory>]
[<InlineData(1u, 50, 0x87205c18u)>]
[<InlineData(9u, 50, 0x6b5d1a4eu)>]
[<InlineData(2026u, 50, 0x09eb6b7fu)>]
let ``gives the known answers`` seed n answer = Assert.Equal(answer, Regex.run seed n)
