using System.Text;

namespace Arena;

public static class Parse
{
    static string Sheet(Dice dice, int terms)
    {
        var text = new StringBuilder();
        var open = 0;
        for (var i = 0; i < terms; i++)
        {
            if (i > 0) text.Append($" {"+-*/"[(int)(dice.Roll() >> 28 & 3)]} ");
            if (dice.Roll() >> 30 == 0 && open < 8)
            {
                text.Append('(');
                open++;
            }
            var value = dice.Roll();
            text.Append(value >> 28 == 0 ? "x" : $"{value >> 8 & 65535}");
            if (dice.Roll() >> 30 == 0 && open > 0)
            {
                text.Append(')');
                open--;
            }
        }
        return text.Append(')', open).ToString();
    }

    class Parser(string text, uint x)
    {
        int at;

        /// Skips blanks and returns the next character, or 0 at the end.
        char Peek()
        {
            while (at < text.Length && text[at] == ' ') at++;
            return at < text.Length ? text[at] : '\0';
        }

        uint Factor()
        {
            var c = Peek();
            if (c == 'x')
            {
                at++;
                return x;
            }
            var value = 0u;
            if (c == '(')
            {
                at++;
                value = Expression();
                Peek();
                at++;
                return value;
            }
            for (; at < text.Length && char.IsAsciiDigit(text[at]); at++) value = value * 10 + text[at] - '0';
            return value;
        }

        uint Term()
        {
            var value = Factor();
            while (Peek() is '*' or '/')
            {
                if (text[at++] == '*') value *= Factor();
                else value /= Factor();
            }
            return value;
        }

        public uint Expression()
        {
            var value = Term();
            while (Peek() is '+' or '-')
            {
                if (text[at++] == '+') value += Term();
                else value -= Term();
            }
            return value;
        }
    }

    public static uint Run(uint seed, int terms, int rounds)
    {
        var text = Sheet(new Dice(seed), terms);
        var total = 0u;
        for (var r = 0u; r < rounds; r++)
        {
            total *= 33;
            try
            {
                total += new Parser(text, seed + r).Expression();
            }
            catch (DivideByZeroException)
            {
                total += 57005;
            }
        }
        return total;
    }
}
