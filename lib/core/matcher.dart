/// Finds the demo exercise in the dataset for a workout exercise name.
/// Runs at import time (`tool/import_web.dart`); the app ships the result.
library;

import 'sessions.dart';

class ExerciseRecord {
  const ExerciseRecord({
    required this.name,
    required this.bodyPart,
    required this.target,
    required this.equipment,
    required this.secondaryMuscles,
  });

  final String name;
  final String bodyPart;
  final String target;
  final String equipment;
  final List<String> secondaryMuscles;
}

String normalizeName(String s) =>
    s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9\s]'), '').replaceAll(RegExp(r'\s+'), ' ').trim();

String singularize(String w) => w.length > 4 && w.endsWith('s') && !w.endsWith('ss') ? w.substring(0, w.length - 1) : w;

const _focusBodyParts = {
  FocusArea.upper: {'chest', 'back', 'shoulders', 'upper arms'},
  FocusArea.lower: {'upper legs', 'lower legs', 'waist', 'back'},
  FocusArea.fullBody: {'chest', 'back', 'shoulders', 'upper arms', 'upper legs', 'lower legs', 'waist'},
  FocusArea.push: {'chest', 'shoulders', 'upper arms'},
  FocusArea.pull: {'back', 'upper arms', 'shoulders'},
  FocusArea.legs: {'upper legs', 'lower legs', 'waist', 'back'},
};

const _focusTargets = {
  FocusArea.upper: {'pectorals', 'lats', 'upper back', 'traps', 'delts', 'biceps', 'triceps'},
  FocusArea.lower: {'quads', 'hamstrings', 'glutes', 'calves', 'abs', 'spine'},
  FocusArea.fullBody: {
    'pectorals',
    'lats',
    'upper back',
    'delts',
    'biceps',
    'triceps',
    'quads',
    'hamstrings',
    'glutes',
    'calves',
    'abs',
  },
  FocusArea.push: {'pectorals', 'delts', 'triceps', 'abs'},
  FocusArea.pull: {'lats', 'biceps', 'traps', 'upper back', 'forearms', 'delts'},
  FocusArea.legs: {'quads', 'hamstrings', 'glutes', 'calves', 'abs', 'spine'},
};

const _keywordHints = <String, (String, String)>{
  'close grip bench press': ('upper arms', 'triceps'),
  'closegrip barbell bench press': ('upper arms', 'triceps'),
  'incline bench press': ('chest', 'pectorals'),
  'incline dumbbell press': ('chest', 'pectorals'),
  'incline smith machine press': ('chest', 'pectorals'),
  'bench press': ('chest', 'pectorals'),
  'chest press': ('chest', 'pectorals'),
  'chest fly': ('chest', 'pectorals'),
  'incline fly': ('chest', 'pectorals'),
  'cable fly': ('chest', 'pectorals'),
  'crossover': ('chest', 'pectorals'),
  'pec deck machine fly': ('chest', 'pectorals'),
  'reverse pec deck': ('shoulders', 'delts'),
  'rear delt': ('shoulders', 'delts'),
  'rear fly': ('shoulders', 'delts'),
  'overhead press': ('shoulders', 'delts'),
  'shoulder press': ('shoulders', 'delts'),
  'lateral raise': ('shoulders', 'delts'),
  'face pull': ('shoulders', 'delts'),
  'reverse fly': ('shoulders', 'delts'),
  'hammer curl': ('upper arms', 'biceps'),
  'preacher curl': ('upper arms', 'biceps'),
  'curl': ('upper arms', 'biceps'),
  'triceps extension': ('upper arms', 'triceps'),
  'triceps pushdown': ('upper arms', 'triceps'),
  'french press': ('upper arms', 'triceps'),
  'overhead extension': ('upper arms', 'triceps'),
  'pushdown': ('upper arms', 'triceps'),
  'chest dip': ('chest', 'pectorals'),
  'dip': ('upper arms', 'triceps'),
  'lat pullover': ('back', 'lats'),
  'pullover': ('back', 'lats'),
  'pulldown': ('back', 'lats'),
  'pullup': ('back', 'lats'),
  'chinup': ('back', 'lats'),
  'row': ('back', 'upper back'),
  'romanian deadlift': ('upper legs', 'glutes'),
  'stiffleg deadlift': ('upper legs', 'hamstrings'),
  'deadlift': ('upper legs', 'glutes'),
  'hip thrust': ('upper legs', 'glutes'),
  'glute bridge': ('upper legs', 'glutes'),
  'back extension': ('back', 'spine'),
  'split squat': ('upper legs', 'quads'),
  'hack squat': ('upper legs', 'quads'),
  'front squat': ('upper legs', 'glutes'),
  'squat': ('upper legs', 'quads'),
  'leg press calf': ('lower legs', 'calves'),
  'calf raise': ('lower legs', 'calves'),
  'leg press': ('upper legs', 'quads'),
  'lunge': ('upper legs', 'quads'),
  'leg curl': ('upper legs', 'hamstrings'),
  'leg extension': ('upper legs', 'quads'),
  'calf': ('lower legs', 'calves'),
  'ab wheel': ('waist', 'abs'),
  'crunch': ('waist', 'abs'),
  'pallof press': ('waist', 'abs'),
  'torso rotation': ('waist', 'abs'),
  'plank': ('waist', 'abs'),
  'dead bug': ('waist', 'abs'),
  'hip abduction': ('upper legs', 'abductors'),
  'hip adduction': ('upper legs', 'adductors'),
  'hip extension': ('upper legs', 'glutes'),
  'pullthrough': ('upper legs', 'glutes'),
  'stepup': ('upper legs', 'glutes'),
  'curtsey': ('upper legs', 'glutes'),
  'sumo deadlift': ('upper legs', 'glutes'),
  'pushup': ('chest', 'pectorals'),
  'leg raise': ('waist', 'abs'),
  'knee raise': ('waist', 'abs'),
};

const _equipmentHints = <String, List<String>>{
  'barbell': ['barbell', 'olympic barbell', 'trap bar'],
  'dumbbell': ['dumbbell'],
  'cable': ['cable'],
  'ezbar': ['ez barbell'],
  'smith': ['smith machine'],
  'machine': ['leverage machine', 'sled machine', 'smith machine'],
  'plate': ['leverage machine'],
  'rope': ['cable', 'rope'],
  'wheel': ['wheel roller'],
};

/// Exact canonical dataset names for exercises whose report phrasing differs
/// from ExerciseDB naming so every single exercise gets the right animated GIF.
const _exactOverrides = <String, String>{
  '30 incline barbell bench press': 'barbell incline bench press',
  'widepronated lat pulldown': 'cable lat pulldown full range of motion',
  'flat dumbbell bench press': 'dumbbell bench press',
  'seated cable row neutral handle': 'cable seated row',
  'standing dumbbell lateral raise': 'dumbbell lateral raise',
  'overhead cable rope triceps extension': 'cable overhead triceps extension (rope attachment)',
  '45 incline dumbbell curl': 'dumbbell incline biceps curl',
  'highbar barbell back squat': 'barbell full squat',
  'barbell romanian deadlift': 'barbell romanian deadlift',
  'dumbbell bulgarian split squat': 'dumbbell single leg split squat',
  'seated leg curl machine': 'lever seated leg curl',
  'standing calf raise': 'lever standing calf raise',
  'kneeling rope cable crunch': 'cable kneeling crunch',
  'chestsupported tbar row': 'lever t bar row',
  'seated dumbbell overhead press': 'dumbbell seated shoulder press',
  'weighted chest dip': 'chest dip',
  'neutralgrip lat pulldown': 'twin handle parallel grip lat pulldown',
  'singlearm cable lateral raise': 'cable one arm lateral raise',
  'machine reverse pec deck fly': 'lever seated reverse fly',
  'ezbar preacher curl': 'ez barbell close grip preacher curl',
  'cable rope triceps pushdown': 'cable pushdown (with rope attachment)',
  'barbell hip thrust': 'barbell glute bridge',
  '45 leg press': 'sled 45° leg press',
  'seated leg extension': 'lever leg extension',
  'straightknee leg press calf raise': 'sled calf press on leg press',
  'hanging leg raise': 'hanging leg raise',
  '30 incline dumbbell press': 'dumbbell incline bench press',
  'weighted pullup': 'pull-up',
  'flat barbell bench press': 'barbell bench press',
  'bentover barbell row': 'barbell bent over row',
  'machine lateral raise': 'lever lateral raise',
  'seated ezbar overhead french press': 'ez barbell seated triceps extension',
  'bayesian behindtheback cable curl': 'cable one arm curl',
  'paused back squat': 'barbell full squat',
  'dumbbell stiffleg deadlift': 'dumbbell stiff leg deadlift',
  'walking dumbbell lunge': 'dumbbell lunge',
  'prone lying leg curl': 'lever lying leg curl',
  'smithmachine standing calf raise': 'smith standing leg calf raise',
  'weighted decline bench crunch': 'weighted decline sit-up',
  'chestsupported plateloaded row': 'lever seated row',
  'standing barbell overhead press': 'barbell standing close grip military press',
  'converging machine chest press': 'lever chest press',
  'supinated lat pulldown': 'cable underhand pulldown',
  'leaning dumbbell lateral raise': 'dumbbell one arm lateral raise with support',
  'highpulley cable rope face pull': 'cable rear delt row (with rope)',
  'alternating dumbbell hammer curl': 'dumbbell alternate hammer curl',
  'closegrip barbell bench press': 'barbell close-grip bench press',
  'smith hip thrust': 'barbell glute bridge two legs on bench (male)',
  'hack squat machine': 'sled hack squat',
  'singleleg extension': 'lever leg extension',
  'standing machine calf raise': 'lever standing calf raise',
  'kneeling ab wheel rollout': 'wheel rollerout',
  'lowincline smith machine press': 'smith incline bench press',
  'singlearm cable lat pulldown': 'cable one arm pulldown',
  'seated cable chest fly lowtohigh': 'cable low fly',
  'chestsupported dumbbell row': 'dumbbell incline row',
  'dualcable crossbody lateral raise': 'cable lateral raise',
  'dualcable rear delt reverse fly': 'cable cross-over revers fly',
  'singlearm overhead cable triceps extension': 'cable standing one arm triceps extension',
  'seated incline hammer curl': 'dumbbell incline hammer curl',
  'front squat': 'barbell front squat',
  'dumbbell romanian deadlift': 'dumbbell romanian deadlift',
  'singleleg standing dumbbell calf raise': 'dumbbell single leg calf raise',
  'cable pallof press': 'band horizontal pallof press',
  'incline bench dumbbell row': 'dumbbell incline row',
  'seated machine shoulder press': 'lever shoulder press',
  'hightolow cable crossover': 'cable standing fly',
  'closegrip vbar lat pulldown': 'cable lateral pulldown with v-bar',
  'standing cable lateral raise': 'cable lateral raise',
  'incline bench chestsupported rear fly': 'dumbbell incline rear lateral raise',
  'machine preacher curl': 'lever preacher curl',
  'barbell glute bridge': 'barbell glute bridge',
  'smith machine squat': 'smith full squat',
  'dumbbell reverse lunge': 'dumbbell rear lunge',
  'hanging knee raise': 'assisted hanging knee raise',
  '15 lowincline dumbbell bench press': 'dumbbell incline bench press',
  'weighted chinup': 'chin-up',
  'pec deck machine fly': 'lever seated fly',
  'singlearm dumbbell row': 'dumbbell one arm bent-over row',
  'incline dumbbell overhead extension': 'dumbbell incline triceps extension',
  'widegrip seated cable row': 'cable seated wide-grip row',
  'singlearm dumbbell overhead press': 'dumbbell one arm shoulder press',
  'straightarm cable lat pullover': 'cable straight arm pulldown',
  'leaning cable lateral raise': 'cable one arm lateral raise',
  'cable preacher curl': 'cable preacher curl',
  'singlearm cable triceps extension': 'cable one arm tricep pushdown',
  'singleleg barbell hip thrust': 'barbell glute bridge',
  '45 back extension': 'hyperextension',
  'bentforward cable crossover': 'cable upper chest crossovers',
  'horizontal cable fly': 'cable middle fly',
  'feetelevated pushup': 'decline push-up',
  'deep pushup': 'deep push up',
  'weighted front plank': 'weighted front plank',
  'cable torso rotation': 'cable twist',
  'dumbbell goblet squat': 'dumbbell goblet squat',
  'barbell sumo deadlift': 'barbell sumo deadlift',
  'dumbbell stepup': 'dumbbell step-up',
  'barbell stepup': 'barbell step-up',
  'seated hip abduction machine': 'lever seated hip abduction',
  'seated hip adduction machine': 'lever seated hip adduction',
  'side bridge hip abduction': 'side bridge hip abduction',
  'cable pullthrough': 'cable pull through (with rope)',
  'cable standing hip extension': 'cable standing hip extension',
  'curtsey squat': 'curtsey squat',
  'dead bug': 'dead bug',
  'assisted pullup': 'assisted pull-up',
};

const _synonyms = <String, List<String>>{
  'face pull': ['rear delt row'],
  'face pulls': ['rear delt row'],
  'reverse pec deck': ['lever seated reverse fly'],
  'chest supported row': ['dumbbell incline row'],
  'seated leg curl': ['lever seated leg curl'],
};

List<String> _words(String norm) => norm.split(' ').where((w) => w.isNotEmpty).map(singularize).toList();

/// Index in [db] of the best demo for [workoutName], or null when nothing
/// scores at least 6.
int? findExercise(String workoutName, FocusArea focus, List<ExerciseRecord> db) {
  final norm = normalizeName(workoutName);

  final override = _exactOverrides[norm];
  if (override != null) {
    final overrideNorm = normalizeName(override);
    final idx = db.indexWhere((ex) => normalizeName(ex.name) == overrideNorm);
    if (idx >= 0) return idx;
  }

  final exact = db.indexWhere((ex) => normalizeName(ex.name) == norm);
  if (exact >= 0) return exact;

  var words = _words(norm);
  final syn = _synonyms[norm];
  if (syn != null) {
    words = {...words, for (final s in syn) ..._words(normalizeName(s))}.toList();
  }
  if (words.isEmpty) return null;

  var bps = {..._focusBodyParts[focus]!};
  var targets = {..._focusTargets[focus]!};
  var kwMatched = false;
  final keys = _keywordHints.keys.toList()..sort((a, b) => b.length.compareTo(a.length));
  for (final kw in keys) {
    if (!norm.contains(kw)) continue;
    if (!kwMatched) {
      bps = {};
      targets = {};
      kwMatched = true;
    }
    bps.add(_keywordHints[kw]!.$1);
    targets.add(_keywordHints[kw]!.$2);
  }

  final equip = <String>{
    for (final e in _equipmentHints.entries)
      if (norm.contains(e.key)) ...e.value,
  };

  int? best;
  var bestScore = double.negativeInfinity;
  for (var i = 0; i < db.length; i++) {
    final ex = db[i];
    final exNorm = normalizeName(ex.name);
    final exWords = _words(exNorm);
    var nameScore = 0;
    for (final w in words) {
      if (exNorm.contains(w)) nameScore += w.length > 3 ? 2 : 1;
      if (exWords.contains(w)) nameScore += w.length > 3 ? 1 : 0;
    }
    if (nameScore == 0) continue;
    var score = nameScore.toDouble();
    final bp = bps.contains(ex.bodyPart);
    final tgt = targets.contains(ex.target);
    if (bp) score += 5;
    if (tgt) score += 3;
    if (equip.contains(ex.equipment) && (bp || tgt)) score += 4;
    for (final sm in ex.secondaryMuscles) {
      if (targets.contains(sm.toLowerCase())) score += 1;
    }
    score -= (exWords.length - words.length).clamp(0, 1 << 20) * 0.5;
    if (score >= 6 && score > bestScore) {
      best = i;
      bestScore = score;
    }
  }
  return best;
}
