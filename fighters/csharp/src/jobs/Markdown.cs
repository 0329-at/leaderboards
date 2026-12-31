using System.Text;

namespace Arena;

public static class Markdown
{
    static string Phrase(Dice dice)
    {
        var parts = new string[3 + (dice.Roll() >> 29)];
        for (var i = 0; i < parts.Length; i++)
        {
            parts[i] = (dice.Roll() >> 28) switch
            {
                0 => $"**{dice.Word()}**",
                1 => $"`{dice.Word()}`",
                2 => "<",
                3 => "&",
                _ => dice.Word(),
            };
        }
        return string.Join(' ', parts);
    }

    static string Document(Dice dice, int blocks)
    {
        var lines = new string[blocks];
        for (var i = 0; i < blocks; i++)
        {
            lines[i] = (dice.Roll() >> 29) switch
            {
                0 => $"{new string('#', 1 + (int)(dice.Roll() >> 30) % 3)} {Phrase(dice)}",
                1 or 2 or 3 => $"- {Phrase(dice)}",
                4 => "",
                _ => Phrase(dice),
            };
        }
        return string.Join('\n', lines);
    }

    static string Inline(string text)
    {
        var html = new StringBuilder();
        bool bold = false, code = false;
        for (var i = 0; i < text.Length; i++)
        {
            switch (text[i])
            {
                case '*' when i + 1 < text.Length && text[i + 1] == '*':
                    bold = !bold;
                    html.Append(bold ? "<b>" : "</b>");
                    i++;
                    break;
                case '`':
                    code = !code;
                    html.Append(code ? "<code>" : "</code>");
                    break;
                case '<':
                    html.Append("&lt;");
                    break;
                case '&':
                    html.Append("&amp;");
                    break;
                default:
                    html.Append(text[i]);
                    break;
            }
        }
        return html.ToString();
    }

    static string Render(string text)
    {
        var html = new StringBuilder();
        var listed = false;
        foreach (var line in text.Split('\n'))
        {
            var item = line.StartsWith("- ");
            if (item != listed)
            {
                html.Append(item ? "<ul>\n" : "</ul>\n");
                listed = item;
            }
            if (item)
            {
                html.Append($"<li>{Inline(line[2..])}</li>\n");
            }
            else if (line.StartsWith('#'))
            {
                var level = line.IndexOf(' ');
                html.Append($"<h{level}>{Inline(line[(level + 1)..])}</h{level}>\n");
            }
            else if (line != "")
            {
                html.Append($"<p>{Inline(line)}</p>\n");
            }
        }
        if (listed) html.Append("</ul>\n");
        return html.ToString();
    }

    public static uint Run(uint seed, int blocks) => Dice.Fnv(Render(Document(new Dice(seed), blocks)));
}
