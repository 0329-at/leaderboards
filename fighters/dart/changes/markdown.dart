import 'kit.dart';

String phrase(Dice dice) => [
  for (var k = 3 + (dice.roll() >> 29); k > 0; k--)
    switch (dice.roll() >> 28) {
      0 => '**${dice.word()}**',
      1 => '`${dice.word()}`',
      2 => '<',
      3 => '&',
      _ => dice.word(),
    },
].join(' ');

String write(Dice dice, int blocks) => [
  for (var i = 0; i < blocks; i++)
    switch (dice.roll() >> 29) {
      0 => '${'#' * (1 + (dice.roll() >> 30) % 3)} ${phrase(dice)}',
      < 4 => '- ${phrase(dice)}',
      4 => '',
      5 =>
        '| ${[for (var k = 2 + (dice.roll() >> 31); k > 0; k--) phrase(dice)].join(' | ')} |',
      _ => phrase(dice),
    },
].join('\n');

String inline(String text) {
  final out = StringBuffer();
  var bold = false;
  var code = false;
  for (var at = 0; at < text.length; at++) {
    switch (text[at]) {
      case '*' when text.startsWith('**', at):
        bold = !bold;
        out.write(bold ? '<b>' : '</b>');
        at++;
      case '`':
        code = !code;
        out.write(code ? '<code>' : '</code>');
      case '<':
        out.write('&lt;');
      case '&':
        out.write('&amp;');
      case final c:
        out.write(c);
    }
  }
  return '$out';
}

String render(String text) {
  final out = StringBuffer();
  String? inside;
  for (final line in text.split('\n')) {
    final around = switch (line) {
      _ when line.startsWith('- ') => 'ul',
      _ when line.startsWith('| ') => 'table',
      _ => null,
    };
    if (around != inside) {
      if (inside != null) out.writeln('</$inside>');
      if (around != null) out.writeln('<$around>');
      inside = around;
    }
    if (around == 'table') {
      final cells = line.substring(2, line.length - 2).split(' | ');
      out.writeln(
        '<tr>${[for (final cell in cells) '<td>${inline(cell)}</td>'].join()}</tr>',
      );
    } else if (around == 'ul') {
      out.writeln('<li>${inline(line.substring(2))}</li>');
    } else if (line.startsWith('#')) {
      final level = line.indexOf(' ');
      out.writeln('<h$level>${inline(line.substring(level + 1))}</h$level>');
    } else if (line.isNotEmpty) {
      out.writeln('<p>${inline(line)}</p>');
    }
  }
  if (inside != null) out.writeln('</$inside>');
  return '$out';
}

int markdown(int seed, int blocks) =>
    fnv(render(write(Dice(seed), blocks)).codeUnits);
