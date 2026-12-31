package jobs;

public class Parse {
    static String sheet(Dice dice, int terms) {
        var text = new StringBuilder();
        int open = 0;
        for (int i = 0; i < terms; i++) {
            if (i > 0) text.append(' ').append("+-*/".charAt(dice.roll() >>> 28 & 3)).append(' ');
            if (dice.roll() >>> 30 == 0 && open < 8) {
                text.append('(');
                open++;
            }
            int value = dice.roll();
            if (value >>> 28 == 0) text.append('x');
            else text.append(value >>> 8 & 65535);
            if (dice.roll() >>> 30 == 0 && open > 0) {
                text.append(')');
                open--;
            }
        }
        return text.append(")".repeat(open)).toString();
    }

    static class Parser {
        final String text;
        final int x;
        int at;

        Parser(String text, int x) {
            this.text = text;
            this.x = x;
        }

        /** Skips blanks and returns the next character, or 0 at the end. */
        char peek() {
            while (at < text.length() && text.charAt(at) == ' ') at++;
            return at < text.length() ? text.charAt(at) : 0;
        }

        int factor() {
            char c = peek();
            if (c == 'x') {
                at++;
                return x;
            }
            int value = 0;
            if (c == '(') {
                at++;
                value = expression();
                peek();
                at++;
                return value;
            }
            for (; at < text.length() && Character.isDigit(text.charAt(at)); at++) value = value * 10 + text.charAt(at) - '0';
            return value;
        }

        int term() {
            int value = factor();
            for (char c = peek(); c == '*' || c == '/'; c = peek()) {
                at++;
                value = c == '*' ? value * factor() : Integer.divideUnsigned(value, factor());
            }
            return value;
        }

        int expression() {
            int value = term();
            for (char c = peek(); c == '+' || c == '-'; c = peek()) {
                at++;
                value = c == '+' ? value + term() : value - term();
            }
            return value;
        }
    }

    public static int run(int seed, int terms, int rounds) {
        String text = sheet(new Dice(seed), terms);
        int total = 0;
        for (int r = 0; r < rounds; r++) {
            int value;
            try {
                value = new Parser(text, seed + r).expression();
            } catch (ArithmeticException e) {
                value = 57005;
            }
            total = total * 33 + value;
        }
        return total;
    }
}
