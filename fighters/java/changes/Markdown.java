package jobs;

import java.util.Objects;
import java.util.StringJoiner;

public class Markdown {
    static String phrase(Dice dice) {
        var parts = new StringJoiner(" ");
        for (int k = 3 + (dice.roll() >>> 29); k > 0; k--) {
            int dress = dice.roll() >>> 28;
            parts.add(switch (dress) {
                case 0 -> "**" + dice.word() + "**";
                case 1 -> "`" + dice.word() + "`";
                case 2 -> "<";
                case 3 -> "&";
                default -> dice.word();
            });
        }
        return parts.toString();
    }

    static String row(Dice dice) {
        var cells = new StringJoiner(" | ", "| ", " |");
        for (int k = 2 + (dice.roll() >>> 31); k > 0; k--) cells.add(phrase(dice));
        return cells.toString();
    }

    static String document(Dice dice, int blocks) {
        var lines = new StringJoiner("\n");
        for (int i = 0; i < blocks; i++) {
            lines.add(switch (dice.roll() >>> 29) {
                case 0 -> "#".repeat(1 + (dice.roll() >>> 30) % 3) + " " + phrase(dice);
                case 1, 2, 3 -> "- " + phrase(dice);
                case 4 -> "";
                case 5 -> row(dice);
                default -> phrase(dice);
            });
        }
        return lines.toString();
    }

    static String inline(String text) {
        var out = new StringBuilder();
        boolean bold = false, code = false;
        for (int i = 0; i < text.length(); i++) {
            char c = text.charAt(i);
            if (text.startsWith("**", i)) {
                bold = !bold;
                out.append(bold ? "<b>" : "</b>");
                i++;
            } else if (c == '`') {
                code = !code;
                out.append(code ? "<code>" : "</code>");
            } else if (c == '<') {
                out.append("&lt;");
            } else if (c == '&') {
                out.append("&amp;");
            } else {
                out.append(c);
            }
        }
        return out.toString();
    }

    static String render(String text) {
        var out = new StringBuilder();
        String inside = null;
        for (String line : text.split("\n", -1)) {
            String around = line.startsWith("- ") ? "ul" : line.startsWith("| ") ? "table" : null;
            if (!Objects.equals(around, inside)) {
                if (inside != null) out.append("</" + inside + ">\n");
                if (around != null) out.append("<" + around + ">\n");
                inside = around;
            }
            if ("ul".equals(around)) {
                out.append("<li>").append(inline(line.substring(2))).append("</li>\n");
            } else if ("table".equals(around)) {
                out.append("<tr>");
                for (String cell : line.substring(2, line.length() - 2).split(" \\| ")) out.append("<td>").append(inline(cell)).append("</td>");
                out.append("</tr>\n");
            } else if (line.startsWith("#")) {
                int level = line.indexOf(' ');
                out.append("<h" + level + ">").append(inline(line.substring(level + 1))).append("</h" + level + ">\n");
            } else if (!line.isEmpty()) {
                out.append("<p>").append(inline(line)).append("</p>\n");
            }
        }
        if (inside != null) out.append("</" + inside + ">\n");
        return out.toString();
    }

    public static int run(int seed, int blocks) {
        return Dice.fnv(render(document(new Dice(seed), blocks)));
    }
}
