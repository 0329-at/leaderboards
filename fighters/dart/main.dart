import 'dart:convert';
import 'dart:io';

import 'jobs/base64.dart';
import 'jobs/bigint.dart';
import 'jobs/csv.dart';
import 'jobs/dates.dart';
import 'jobs/digest.dart';
import 'jobs/files.dart';
import 'jobs/json.dart';
import 'jobs/life.dart';
import 'jobs/lru.dart';
import 'jobs/markdown.dart';
import 'jobs/matrix.dart';
import 'jobs/mix.dart';
import 'jobs/nbody.dart';
import 'jobs/parse.dart';
import 'jobs/regex.dart';
import 'jobs/route.dart';
import 'jobs/shapes.dart';
import 'jobs/sieve.dart';
import 'jobs/snapshots.dart';
import 'jobs/sort.dart';
import 'jobs/squeeze.dart';
import 'jobs/trees.dart';
import 'jobs/vm.dart';
import 'jobs/words.dart';

const jobs = <String, Function>{
  'base64': base64,
  'bigint': bigint,
  'csv': csv,
  'dates': dates,
  'digest': digest,
  'files': files,
  'json': json,
  'life': life,
  'lru': lru,
  'markdown': markdown,
  'matrix': matrix,
  'mix': mix,
  'nbody': nbody,
  'parse': parse,
  'regex': regex,
  'route': route,
  'shapes': shapes,
  'sieve': sieve,
  'snapshots': snapshots,
  'sort': sort,
  'squeeze': squeeze,
  'trees': trees,
  'vm': vm,
  'words': words,
};

Future<void> main() async {
  await for (final line
      in stdin.transform(utf8.decoder).transform(const LineSplitter())) {
    final [job, ...numbers] = line.split(' ');
    final int answer = Function.apply(jobs[job]!, [
      for (final n in numbers) int.parse(n),
    ]);
    print(answer.toRadixString(16).padLeft(8, '0'));
  }
}
