// Imports exercise demos from either a local checkout of the web app
// (https://github.com/its-ash/workout.itsash.in) or a git ref in this repo
// (default: `origin/master`).
//
//   dart run tool/import_web.dart                  # reads from origin/master
//   dart run tool/import_web.dart /path/to/web     # reads from checkout dir
//
// Runs the demo matcher for every exercise of every session, then writes
// `assets/data/demos.json` and copies only the GIFs that are used (matched
// exercises and the stretching routine) into `assets/gifs/`.
import 'dart:convert';
import 'dart:io';

import 'package:workout/core/matcher.dart';
import 'package:workout/core/sessions.dart';
import 'package:workout/core/stretches.dart';

String _readTextFromGit(String ref, String path) {
  final res = Process.runSync('git', ['show', '$ref:$path']);
  if (res.exitCode != 0) {
    stderr.writeln('git show $ref:$path failed: ${res.stderr}');
    exit(1);
  }
  return res.stdout as String;
}

List<int> _readBytesFromGit(String ref, String path) {
  final res = Process.runSync('git', ['show', '$ref:$path'], stdoutEncoding: null);
  if (res.exitCode != 0) {
    stderr.writeln('git show $ref:$path failed: ${res.stderr}');
    exit(1);
  }
  return res.stdout as List<int>;
}

void main(List<String> args) {
  final sourceArg = args.isEmpty ? 'git:origin/master' : args.single;
  final isGit = sourceArg.startsWith('git:') || !Directory(sourceArg).existsSync();
  final gitRef = sourceArg.startsWith('git:') ? sourceArg.substring(4) : sourceArg;

  final exercisesRaw = isGit
      ? _readTextFromGit(gitRef, 'public/data/exercises.json')
      : File('$sourceArg/public/data/exercises.json').readAsStringSync();

  final raw = (jsonDecode(exercisesRaw) as List).cast<Map<String, dynamic>>();
  final db = [
    for (final r in raw)
      ExerciseRecord(
        name: r['name'] as String,
        bodyPart: r['body_part'] as String,
        target: r['target'] as String,
        equipment: r['equipment'] as String,
        secondaryMuscles: (r['secondary_muscles'] as List).cast<String>(),
      ),
  ];

  final demos = <String, String>{};
  final exercises = <String, Map<String, dynamic>>{};
  final gifs = <String>{};
  final missing = <String>[];

  for (final s in workoutSessions) {
    for (final ex in s.exercises) {
      if (ex.isCardio) continue;
      final key = '${s.focus.name}|${ex.name}';
      if (demos.containsKey(key)) continue;
      final i = findExercise(ex.name, s.focus, db);
      if (i == null) {
        missing.add(key);
        continue;
      }
      final r = raw[i];
      final id = r['id'] as String;
      final gif = (r['gif_url'] as String).split('/').last;
      demos[key] = id;
      gifs.add(gif);
      exercises[id] = {
        'name': r['name'],
        'target': r['target'],
        'equipment': r['equipment'],
        'secondary': r['secondary_muscles'],
        'steps': {'en': (r['instruction_steps'] as Map)['en'], 'hi': (r['instruction_steps'] as Map)['hi']},
        'gif': gif,
      };
    }
  }
  gifs.addAll(stretchingRoutine.map((s) => s.gif));

  final out = Directory('assets/gifs');
  if (out.existsSync()) out.deleteSync(recursive: true);
  out.createSync(recursive: true);
  var bytes = 0;
  for (final g in gifs) {
    final dst = File('${out.path}/$g');
    if (isGit) {
      final data = _readBytesFromGit(gitRef, 'public/data/videos/$g');
      dst.writeAsBytesSync(data);
      bytes += data.length;
    } else {
      final src = File('$sourceArg/public/data/videos/$g');
      src.copySync(dst.path);
      bytes += src.lengthSync();
    }
  }

  final attribution = raw.first['attribution'];
  Directory('assets/data').createSync(recursive: true);
  File('assets/data/demos.json').writeAsStringSync(
    const JsonEncoder.withIndent(' ').convert({
      'attribution': attribution,
      'demos': Map.fromEntries(demos.entries.toList()..sort((a, b) => a.key.compareTo(b.key))),
      'exercises': Map.fromEntries(exercises.entries.toList()..sort((a, b) => a.key.compareTo(b.key))),
    }),
  );

  stdout.writeln(
    '${demos.length} entries matched to ${exercises.length} exercises; '
    '${gifs.length} GIFs, ${(bytes / 1e6).toStringAsFixed(1)} MB',
  );
  if (missing.isNotEmpty) stdout.writeln('No demo: ${missing.join(', ')}');
}
