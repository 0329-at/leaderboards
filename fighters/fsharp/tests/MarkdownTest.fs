module MarkdownTest

open Xunit

[<Theory>]
[<InlineData(1u, 40, 0xadd0e289u)>]
[<InlineData(9u, 40, 0xcea4829bu)>]
[<InlineData(2026u, 40, 0x2030048cu)>]
let ``gives the known answers`` seed blocks answer =
    Assert.Equal(answer, Markdown.run seed blocks)
