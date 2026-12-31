module FilesTest

open Xunit

[<Theory>]
[<InlineData(1u, 20, 0x8540c784u)>]
[<InlineData(9u, 20, 0x49280aa7u)>]
[<InlineData(2026u, 20, 0xf8275eeeu)>]
let ``gives the known answers`` seed n answer = Assert.Equal(answer, Files.run seed n)
