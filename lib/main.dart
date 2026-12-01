import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyGymLogApp());
}

class MyGymLogApp extends StatelessWidget {
  const MyGymLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '重訓紀錄本',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF1976D2),
        scaffoldBackgroundColor: const Color(0xFFF3F4F6),
        fontFamily: 'PingFang TC',
      ),
      home: const MainGymScreen(),
    );
  }
}

// ==================== 資料模型 ====================

class ExerciseDef {
  String id;
  String name;
  String muscle;
  String equipment;
  String mode; // 'strength' | 'treadmill' | 'cardio' | 'time'
  int restSec;
  int? lastUsedAtMs;
  bool isCustom;

  ExerciseDef({
    required this.id,
    required this.name,
    required this.muscle,
    required this.equipment,
    required this.mode,
    required this.restSec,
    this.lastUsedAtMs,
    this.isCustom = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'muscle': muscle,
        'equipment': equipment,
        'mode': mode,
        'restSec': restSec,
        'lastUsedAtMs': lastUsedAtMs,
        'isCustom': isCustom,
      };

  factory ExerciseDef.fromJson(Map<String, dynamic> json) => ExerciseDef(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        muscle: json['muscle'] ?? '胸部',
        equipment: json['equipment'] ?? '槓鈴',
        mode: json['mode'] ?? 'strength',
        restSec: (json['restSec'] ?? 90) as int,
        lastUsedAtMs: json['lastUsedAtMs'] as int?,
        isCustom: (json['isCustom'] ?? false) as bool,
      );
}

class SetRecord {
  double weightKg;
  int reps;
  String unit; // 'kg' | 'lbs'
  bool completed;
  int kcal;
  bool isNewPR;
  double prDiffKg;

  SetRecord({
    required this.weightKg,
    required this.reps,
    this.unit = 'kg',
    this.completed = false,
    this.kcal = 0,
    this.isNewPR = false,
    this.prDiffKg = 0.0,
  });

  Map<String, dynamic> toJson() => {
        'weightKg': weightKg,
        'reps': reps,
        'unit': unit,
        'completed': completed,
        'kcal': kcal,
        'isNewPR': isNewPR,
        'prDiffKg': prDiffKg,
      };

  factory SetRecord.fromJson(Map<String, dynamic> json) => SetRecord(
        weightKg: (json['weightKg'] ?? 20.0).toDouble(),
        reps: (json['reps'] ?? 12) as int,
        unit: json['unit'] ?? 'kg',
        completed: (json['completed'] ?? false) as bool,
        kcal: (json['kcal'] ?? 0) as int,
        isNewPR: (json['isNewPR'] ?? false) as bool,
        prDiffKg: (json['prDiffKg'] ?? 0.0).toDouble(),
      );
}

class ActiveExercise {
  String instanceId;
  String exerciseId;
  String name;
  String muscle;
  String equipment;
  String mode;
  int restSec;
  int coachSuggestSec;
  String lastRecordText;
  double bestWeightKg;
  List<SetRecord> sets;
  // 跑步機／有氧／計時參數
  int minutes;
  double speedKmh;
  double inclinePct;
  bool cardioCompleted;
  int cardioKcal;

  ActiveExercise({
    required this.instanceId,
    required this.exerciseId,
    required this.name,
    required this.muscle,
    required this.equipment,
    required this.mode,
    required this.restSec,
    required this.coachSuggestSec,
    this.lastRecordText = '尚無上次紀錄',
    this.bestWeightKg = 0.0,
    required this.sets,
    this.minutes = 15,
    this.speedKmh = 6.0,
    this.inclinePct = 8.0,
    this.cardioCompleted = false,
    this.cardioKcal = 0,
  });

  Map<String, dynamic> toJson() => {
        'instanceId': instanceId,
        'exerciseId': exerciseId,
        'name': name,
        'muscle': muscle,
        'equipment': equipment,
        'mode': mode,
        'restSec': restSec,
        'coachSuggestSec': coachSuggestSec,
        'lastRecordText': lastRecordText,
        'bestWeightKg': bestWeightKg,
        'sets': sets.map((e) => e.toJson()).toList(),
        'minutes': minutes,
        'speedKmh': speedKmh,
        'inclinePct': inclinePct,
        'cardioCompleted': cardioCompleted,
        'cardioKcal': cardioKcal,
      };

  factory ActiveExercise.fromJson(Map<String, dynamic> json) => ActiveExercise(
        instanceId: json['instanceId'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
        exerciseId: json['exerciseId'] ?? '',
        name: json['name'] ?? '',
        muscle: json['muscle'] ?? '',
        equipment: json['equipment'] ?? '',
        mode: json['mode'] ?? 'strength',
        restSec: (json['restSec'] ?? 90) as int,
        coachSuggestSec: (json['coachSuggestSec'] ?? 90) as int,
        lastRecordText: json['lastRecordText'] ?? '尚無上次紀錄',
        bestWeightKg: (json['bestWeightKg'] ?? 0.0).toDouble(),
        sets: (json['sets'] as List<dynamic>? ?? [])
            .map((e) => SetRecord.fromJson(e as Map<String, dynamic>))
            .toList(),
        minutes: (json['minutes'] ?? 15) as int,
        speedKmh: (json['speedKmh'] ?? 6.0).toDouble(),
        inclinePct: (json['inclinePct'] ?? 8.0).toDouble(),
        cardioCompleted: (json['cardioCompleted'] ?? false) as bool,
        cardioKcal: (json['cardioKcal'] ?? 0) as int,
      );
}

class SavedRoutine {
  String id;
  String name;
  List> exercisesTemplate;

  SavedRoutine({
    required this.id,
    required this.name,
    required this.exercisesTemplate,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'exercisesTemplate': exercisesTemplate,
      };

  factory SavedRoutine.fromJson(Map<String, dynamic> json) => SavedRoutine(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        exercisesTemplate: (json['exercisesTemplate'] as List<dynamic>? ?? [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList(),
      );
}

class CompletedSession {
  String dateStr;
  double totalVolumeKg;
  int totalKcal;
  int totalSets;
  int durationSec;
  List<String> newPRs;
  List> exerciseBreakdown;

  CompletedSession({
    required this.dateStr,
    required this.totalVolumeKg,
    required this.totalKcal,
    required this.totalSets,
    required this.durationSec,
    required this.newPRs,
    required this.exerciseBreakdown,
  });

  Map<String, dynamic> toJson() => {
        'dateStr': dateStr,
        'totalVolumeKg': totalVolumeKg,
        'totalKcal': totalKcal,
        'totalSets': totalSets,
        'durationSec': durationSec,
        'newPRs': newPRs,
        'exerciseBreakdown': exerciseBreakdown,
      };

  factory CompletedSession.fromJson(Map<String, dynamic> json) => CompletedSession(
        dateStr: json['dateStr'] ?? '',
        totalVolumeKg: (json['totalVolumeKg'] ?? 0).toDouble(),
        totalKcal: (json['totalKcal'] ?? 0) as int,
        totalSets: (json['totalSets'] ?? 0) as int,
        durationSec: (json['durationSec'] ?? 0) as int,
        newPRs: List<String>.from(json['newPRs'] ?? []),
        exerciseBreakdown: (json['exerciseBreakdown'] as List<dynamic>? ?? [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList(),
      );
}

// ==================== 主畫面與狀態管理 ====================

class MainGymScreen extends StatefulWidget {
  const MainGymScreen({super.key});

  @override
  State<MainGymScreen> createState() => _MainGymScreenState();
}

class _MainGymScreenState extends State<MainGymScreen> {
  // 本機儲存設定
  double currentWeightKg = 68.0;
  double targetWeightKg = 74.0;
  bool soundEnabled = true;
  bool vibrationEnabled = true;
  int warningSec = 5;

  // 視圖狀態: 'workout' | 'home'
  String viewMode = 'workout';

  // 資料庫與紀錄
  List<ExerciseDef> exercisesLibrary = [];
  Map<String, int> exerciseRestMemory = {};
  Map<String, String> lastExerciseRecord = {};
  Map<String, double> bestPRRecord = {};
  List<SavedRoutine> savedRoutines = [];
  List<CompletedSession> completedSessions = [];

  // 目前訓練進行中狀態
  List<ActiveExercise> activeWorkout = [];
  int workoutElapsedSec = 0;
  Timer? _workoutClockTimer;

  // 卡片內專屬休息倒數狀態
  String? restingInstanceId;
  int restRemainingSec = 0;
  int restTotalSec = 90;
  Timer? _restTimer;

  // 倒數結束橫幅通知
  bool showRestDoneBanner = false;
  Timer? _bannerTimer;

  // 底部快捷展開面板: 'none' | 'routines' | 'presets' | 'settings'
  String activeBottomPanel = 'none';

  @override
  void initState() {
    super.initState();
    _loadLocalData();
    _startWorkoutClock();
  }

  @override
  void dispose() {
    _workoutClockTimer?.cancel();
    _restTimer?.cancel();
    _bannerTimer?.cancel();
    super.dispose();
  }

  void _startWorkoutClock() {
    _workoutClockTimer?.cancel();
    _workoutClockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (viewMode == 'workout') {
        setState(() {
          workoutElapsedSec++;
        });
      }
    });
  }

  // ==================== 本機資料讀寫 ====================

  Future<void> _loadLocalData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      currentWeightKg = prefs.getDouble('currentWeightKg') ?? 68.0;
      targetWeightKg = prefs.getDouble('targetWeightKg') ?? 74.0;
      soundEnabled = prefs.getBool('soundEnabled') ?? true;
      vibrationEnabled = prefs.getBool('vibrationEnabled') ?? true;
      warningSec = prefs.getInt('warningSec') ?? 5;

      final libStr = prefs.getString('exercisesLibrary');
      if (libStr != null) {
        final list = jsonDecode(libStr) as List<dynamic>;
        exercisesLibrary = list.map((e) => ExerciseDef.fromJson(e)).toList();
      } else {
        exercisesLibrary = _defaultExercisesLibrary();
      }

      final restStr = prefs.getString('exerciseRestMemory');
      if (restStr != null) {
        exerciseRestMemory = Map<String, int>.from(jsonDecode(restStr));
      }

      final lastStr = prefs.getString('lastExerciseRecord');
      if (lastStr != null) {
        lastExerciseRecord = Map<String, String>.from(jsonDecode(lastStr));
      }

      final prStr = prefs.getString('bestPRRecord');
      if (prStr != null) {
        final rawMap = jsonDecode(prStr) as Map<String, dynamic>;
        bestPRRecord = rawMap.map((k, v) => MapEntry(k, (v as num).toDouble()));
      }

      final routinesStr = prefs.getString('savedRoutines');
      if (routinesStr != null) {
        final list = jsonDecode(routinesStr) as List<dynamic>;
        savedRoutines = list.map((e) => SavedRoutine.fromJson(e)).toList();
      } else {
        savedRoutines = _defaultRoutines();
      }

      final sessionsStr = prefs.getString('completedSessions');
      if (sessionsStr != null) {
        final list = jsonDecode(sessionsStr) as List<dynamic>;
        completedSessions = list.map((e) => CompletedSession.fromJson(e)).toList();
      }

      if (activeWorkout.isEmpty) {
        _loadRoutineIntoWorkout(savedRoutines.first, silent: true);
      }
    });
  }

  Future<void> _saveLocalData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('currentWeightKg', currentWeightKg);
    await prefs.setDouble('targetWeightKg', targetWeightKg);
    await prefs.setBool('soundEnabled', soundEnabled);
    await prefs.setBool('vibrationEnabled', vibrationEnabled);
    await prefs.setInt('warningSec', warningSec);
    await prefs.setString(
        'exercisesLibrary', jsonEncode(exercisesLibrary.map((e) => e.toJson()).toList()));
    await prefs.setString('exerciseRestMemory', jsonEncode(exerciseRestMemory));
    await prefs.setString('lastExerciseRecord', jsonEncode(lastExerciseRecord));
    await prefs.setString('bestPRRecord', jsonEncode(bestPRRecord));
    await prefs.setString(
        'savedRoutines', jsonEncode(savedRoutines.map((e) => e.toJson()).toList()));
    await prefs.setString(
        'completedSessions', jsonEncode(completedSessions.map((e) => e.toJson()).toList()));
  }

  // ==================== 計算公式 ====================

  int calcStrengthKcal(double weightKg, int reps) {
    final raw = ((weightKg * reps * 0.015) + 1.8) * (currentWeightKg / 68.0);
    final rounded = raw.round();
    return rounded < 2 ? 2 : rounded;
  }

  int calcTreadmillKcal(double speedKmh, double inclinePct, int minutes) {
    final raw = ((speedKmh * 0.9) + (inclinePct * 0.45) + 2.5) *
        (minutes / 60.0) *
        currentWeightKg;
    final rounded = raw.round();
    return rounded < 5 ? 5 : rounded;
  }

  double kgToLbs(double kg) => double.parse((kg * 2.20462).toStringAsFixed(1));
  double lbsToKg(double lbs) => double.parse((lbs / 2.20462).toStringAsFixed(2));

  String formatTimeAgo(int? lastUsedAtMs) {
    if (lastUsedAtMs == null || lastUsedAtMs <= 0) return '';
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final diffHours = (nowMs - lastUsedAtMs) / (1000 * 60 * 60);
    if (diffHours < 1) return '剛剛';
    if (diffHours < 24) return '${diffHours.floor()}小時前';
    return '${(diffHours / 24).floor()}天前';
  }

  String formatSec(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String formatDurationHeader(int totalSeconds) {
    final h = totalSeconds ~/ 3600;
    final m = (totalSeconds % 3600) ~/ 60;
    final s = totalSeconds % 60;
    if (h > 0) return '${h}h ${m}m';
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  // 僅統計已完成組數的總重量、總卡路里、總組數
  double get totalCompletedVolumeKg {
    double sum = 0;
    for (final ex in activeWorkout) {
      if (ex.mode == 'strength') {
        for (final s in ex.sets) {
          if (s.completed) sum += s.weightKg * s.reps;
        }
      }
    }
    return sum;
  }

  int get totalCompletedKcal {
    int sum = 0;
    for (final ex in activeWorkout) {
      if (ex.mode == 'strength') {
        for (final s in ex.sets) {
          if (s.completed) sum += s.kcal;
        }
      } else {
        if (ex.cardioCompleted) sum += ex.cardioKcal;
      }
    }
    return sum;
  }

  int get totalCompletedSets {
    int count = 0;
    for (final ex in activeWorkout) {
      if (ex.mode == 'strength') {
        count += ex.sets.where((s) => s.completed).length;
      } else if (ex.cardioCompleted) {
        count += 1;
      }
    }
    return count;
  }

  // ==================== 休息倒數控制 ====================

  void _startExerciseRestTimer(ActiveExercise ex) {
    _restTimer?.cancel();
    _bannerTimer?.cancel();
    setState(() {
      showRestDoneBanner = false;
      restingInstanceId = ex.instanceId;
      restTotalSec = ex.restSec;
      restRemainingSec = ex.restSec;
    });

    _restTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (restRemainingSec > 1) {
        setState(() {
          restRemainingSec--;
        });
        if (restRemainingSec <= warningSec) {
          if (vibrationEnabled) HapticFeedback.mediumImpact();
          if (soundEnabled) SystemSound.play(SystemSoundType.click);
        }
      } else {
        timer.cancel();
        if (vibrationEnabled) HapticFeedback.heavyImpact();
        if (soundEnabled) SystemSound.play(SystemSoundType.alert);
        setState(() {
          restRemainingSec = 0;
          restingInstanceId = null;
          showRestDoneBanner = true;
        });
        _bannerTimer = Timer(const Duration(seconds: 6), () {
          if (mounted) {
            setState(() => showRestDoneBanner = false);
          }
        });
      }
    });
  }

  void _stopRestTimer() {
    _restTimer?.cancel();
    _bannerTimer?.cancel();
    setState(() {
      restingInstanceId = null;
      restRemainingSec = 0;
      showRestDoneBanner = false;
    });
  }

  void _updateExerciseRestSec(ActiveExercise ex, int newSec) {
    final clamped = newSec.clamp(15, 600);
    setState(() {
      ex.restSec = clamped;
      exerciseRestMemory[ex.exerciseId] = clamped;
      if (restingInstanceId == ex.instanceId) {
        restTotalSec = clamped;
        restRemainingSec = clamped;
      }
      // 同步更新已存課表中的該動作秒數
      for (final r in savedRoutines) {
        for (final item in r.exercisesTemplate) {
          if (item['exerciseId'] == ex.exerciseId) {
            item['restSec'] = clamped;
          }
        }
      }
    });
    _saveLocalData();
  }

  // ==================== 完成訓練與儀式感結算 ====================

  void _finishWorkoutRitual() {
    // 1. 停止任何進行中倒數與橫幅
    _stopRestTimer();

    final completedSetsCount = totalCompletedSets;
    if (completedSetsCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('目前尚未勾選任何已完成組數喔！請先勾選至少一組再按完成。')),
      );
      return;
    }

    final finalVolume = totalCompletedVolumeKg;
    final finalKcal = totalCompletedKcal;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final now = DateTime.now();
    final dateStr =
        '${now.year}/${now.month.toString().padLeft(2, '0')}/${now.day.toString().padLeft(2, '0')} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final List<String> achievedPRs = [];
    final List> breakdown = [];

    setState(() {
      for (final ex in activeWorkout) {
        if (ex.mode == 'strength') {
          final doneSets = ex.sets.where((s) => s.completed).toList();
          if (doneSets.isEmpty) continue;

          // 更新動作庫「上次使用時間」
          for (final def in exercisesLibrary) {
            if (def.id == ex.exerciseId) {
              def.lastUsedAtMs = nowMs;
            }
          }

          // 找出本次最高重量
          double sessionMaxKg = 0;
          int exKcal = 0;
          for (final s in doneSets) {
            exKcal += s.kcal;
            if (s.weightKg > sessionMaxKg) sessionMaxKg = s.weightKg;
          }
          final prevBest = bestPRRecord[ex.exerciseId] ?? 0.0;
          if (sessionMaxKg > prevBest) {
            achievedPRs.add('${ex.name} (${sessionMaxKg.toStringAsFixed(1)} kg)');
            bestPRRecord[ex.exerciseId] = sessionMaxKg;
          }

          final lastSet = doneSets.last;
          lastExerciseRecord[ex.exerciseId] =
              '${lastSet.weightKg.toStringAsFixed(1)}kg × ${lastSet.reps}次 (${doneSets.length}組)';

          breakdown.add({
            'name': ex.name,
            'sets': doneSets.length,
            'kcal': exKcal,
          });
        } else {
          if (!ex.cardioCompleted) continue;
          for (final def in exercisesLibrary) {
            if (def.id == ex.exerciseId) {
              def.lastUsedAtMs = nowMs;
            }
          }
          lastExerciseRecord[ex.exerciseId] =
              '${ex.minutes}分 · ${ex.speedKmh}km/h · 斜坡${ex.inclinePct}%';
          breakdown.add({
            'name': ex.name,
            'sets': 1,
            'kcal': ex.cardioKcal,
          });
        }
      }

      final session = CompletedSession(
        dateStr: dateStr,
        totalVolumeKg: finalVolume,
        totalKcal: finalKcal,
        totalSets: completedSetsCount,
        durationSec: workoutElapsedSec,
        newPRs: achievedPRs,
        exerciseBreakdown: breakdown,
      );
      completedSessions.insert(0, session);
    });

    _saveLocalData();
    if (vibrationEnabled) HapticFeedback.heavyImpact();

    // 2. 跳出完成儀式感結算彈窗
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final progressRatio =
            ((currentWeightKg - 60) / (targetWeightKg - 60)).clamp(0.0, 1.0);
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE8F5E9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.emoji_events_rounded,
                      color: Color(0xFF2E7D32), size: 38),
                ),
                const SizedBox(height: 14),
                const Text(
                  '訓練完成！太棒了',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  '本次訓練數據已永久保存至本機',
                  style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _ritualStatItem(
                          '${finalVolume.toStringAsFixed(0)} kg', '總訓練量'),
                      _ritualStatItem('$finalKcal kcal', '消耗熱量'),
                      _ritualStatItem('$completedSetsCount 組', '完成組數'),
                    ],
                  ),
                ),
                if (achievedPRs.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFFE082)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('🔥 本次突破個人最佳 PR：',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFB45309),
                                fontSize: 13)),
                        const SizedBox(height: 4),
                        ...achievedPRs.map((p) => Text('• $p',
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w600))),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('增肌體重進度 (${currentWeightKg.toStringAsFixed(1)} kg)',
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600)),
                    Text('目標 ${targetWeightKg.toStringAsFixed(1)} kg',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progressRatio,
                    minHeight: 8,
                    backgroundColor: Colors.grey[200],
                    color: const Color(0xFF1976D2),
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF111827),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      setState(() {
                        workoutElapsedSec = 0;
                        // 重置打勾狀態方便下次再練
                        for (final ex in activeWorkout) {
                          ex.cardioCompleted = false;
                          for (final s in ex.sets) {
                            s.completed = false;
                            s.isNewPR = false;
                          }
                        }
                        viewMode = 'home';
                      });
                    },
                    icon: const Icon(Icons.home_rounded),
                    label: const Text('回到訓練首頁',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _ritualStatItem(String val, String label) {
    return Column(
      children: [
        Text(val,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }

  // ==================== 載入課表與新增動作 ====================

  void _loadRoutineIntoWorkout(SavedRoutine routine, {bool silent = false}) {
    _stopRestTimer();
    final List<ActiveExercise> loaded = [];
    for (int i = 0; i < routine.exercisesTemplate.length; i++) {
      final t = routine.exercisesTemplate[i];
      final exId = t['exerciseId'] as String;
      final def = exercisesLibrary.firstWhere(
        (e) => e.id == exId,
        orElse: () => ExerciseDef(
          id: exId,
          name: t['name'] ?? '自訂動作',
          muscle: t['muscle'] ?? '胸部',
          equipment: t['equipment'] ?? '槓鈴',
          mode: t['mode'] ?? 'strength',
          restSec: (t['restSec'] ?? 90) as int,
        ),
      );
      final rememberedRest = exerciseRestMemory[exId] ?? def.restSec;
      final prevBest = bestPRRecord[exId] ?? 0.0;
      final lastRec = lastExerciseRecord[exId] ?? '尚無上次紀錄';

      final rawSets = (t['sets'] as List<dynamic>? ?? []);
      final sets = rawSets.map((s) {
        final w = (s['weightKg'] ?? 20.0).toDouble();
        final r = (s['reps'] ?? 12) as int;
        return SetRecord(
          weightKg: w,
          reps: r,
          unit: s['unit'] ?? 'kg',
          completed: false,
          kcal: calcStrengthKcal(w, r),
        );
      }).toList();

      final mins = (t['minutes'] ?? 15) as int;
      final spd = (t['speedKmh'] ?? 6.0).toDouble();
      final inc = (t['inclinePct'] ?? 8.0).toDouble();

      loaded.add(ActiveExercise(
        instanceId: '${DateTime.now().millisecondsSinceEpoch}_$i',
        exerciseId: def.id,
        name: def.name,
        muscle: def.muscle,
        equipment: def.equipment,
        mode: def.mode,
        restSec: rememberedRest,
        coachSuggestSec: def.restSec,
        lastRecordText: lastRec,
        bestWeightKg: prevBest,
        sets: sets.isEmpty
            ? [
                SetRecord(
                    weightKg: 20.0, reps: 12, kcal: calcStrengthKcal(20.0, 12)),
                SetRecord(
                    weightKg: 20.0, reps: 12, kcal: calcStrengthKcal(20.0, 12)),
                SetRecord(
                    weightKg: 20.0, reps: 12, kcal: calcStrengthKcal(20.0, 12)),
              ]
            : sets,
        minutes: mins,
        speedKmh: spd,
        inclinePct: inc,
        cardioKcal: calcTreadmillKcal(spd, inc, mins),
      ));
    }

    setState(() {
      activeWorkout = loaded;
      workoutElapsedSec = 0;
      viewMode = 'workout';
      activeBottomPanel = 'none';
    });

    if (!silent) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已載入整套課表「${routine.name}」')),
      );
    }
  }

  void _addExerciseToWorkout(ExerciseDef def) {
    final rememberedRest = exerciseRestMemory[def.id] ?? def.restSec;
    final prevBest = bestPRRecord[def.id] ?? 0.0;
    final lastRec = lastExerciseRecord[def.id] ?? '尚無上次紀錄';
    final initW = prevBest > 0 ? prevBest : 20.0;

    setState(() {
      activeWorkout.add(ActiveExercise(
        instanceId: '${DateTime.now().millisecondsSinceEpoch}_${activeWorkout.length}',
        exerciseId: def.id,
        name: def.name,
        muscle: def.muscle,
        equipment: def.equipment,
        mode: def.mode,
        restSec: rememberedRest,
        coachSuggestSec: def.restSec,
        lastRecordText: lastRec,
        bestWeightKg: prevBest,
        sets: [
          SetRecord(
              weightKg: initW, reps: 12, kcal: calcStrengthKcal(initW, 12)),
          SetRecord(
              weightKg: initW, reps: 12, kcal: calcStrengthKcal(initW, 12)),
          SetRecord(
              weightKg: initW, reps: 12, kcal: calcStrengthKcal(initW, 12)),
        ],
        minutes: 15,
        speedKmh: 6.0,
        inclinePct: 8.0,
        cardioKcal: calcTreadmillKcal(6.0, 8.0, 15),
      ));
      viewMode = 'workout';
    });
  }

  // ==================== 重量／次數微調彈窗（對齊截圖） ====================

  void _openSetEditorModal(ActiveExercise ex, int setIndex) {
    final targetSet = ex.sets[setIndex];
    double tempWeightKg = targetSet.weightKg;
    int tempReps = targetSet.reps;
    String tempUnit = targetSet.unit;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final displayWeight = tempUnit == 'kg'
                ? tempWeightKg.toStringAsFixed(tempWeightKg % 1 == 0 ? 0 : 1)
                : kgToLbs(tempWeightKg).toStringAsFixed(0);
            final convertedHint = tempUnit == 'kg'
                ? '= ${kgToLbs(tempWeightKg).toStringAsFixed(0)} lbs'
                : '= ${tempWeightKg.toStringAsFixed(1)} kg';

            void adjustWeight(double deltaKg) {
              setModalState(() {
                tempWeightKg = (tempWeightKg + deltaKg).clamp(0.0, 500.0);
                tempWeightKg = double.parse(tempWeightKg.toStringAsFixed(1));
              });
            }

            void adjustReps(int deltaReps) {
              setModalState(() {
                tempReps = (tempReps + deltaReps).clamp(1, 200);
              });
            }

            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // 上方左右雙欄：重量（含 kg/lbs 切換與即時換算） vs 次數
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text('重量',
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold)),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () {
                                    setModalState(() {
                                      tempUnit =
                                          tempUnit == 'kg' ? 'lbs' : 'kg';
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF3F4F6),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        Text('kg',
                                            style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: tempUnit == 'kg'
                                                    ? FontWeight.w800
                                                    : FontWeight.normal,
                                                color: tempUnit == 'kg'
                                                    ? Colors.black
                                                    : Colors.grey)),
                                        const SizedBox(width: 6),
                                        Text('lbs',
                                            style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: tempUnit == 'lbs'
                                                    ? FontWeight.w800
                                                    : FontWeight.normal,
                                                color: tempUnit == 'lbs'
                                                    ? Colors.black
                                                    : Colors.grey)),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(displayWeight,
                                style: const TextStyle(
                                    fontSize: 32, fontWeight: FontWeight.w800)),
                            const Divider(indent: 24, endIndent: 24),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3F4F6),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(convertedHint,
                                  style: TextStyle(
                                      fontSize: 12, color: Colors.grey[700])),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            const Text('次數',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            Text('$tempReps',
                                style: const TextStyle(
                                    fontSize: 32, fontWeight: FontWeight.w800)),
                            const Divider(indent: 24, endIndent: 24),
                            const SizedBox(height: 22),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // 步進按鍵：- 0.5kg + / - 1次 +
                  Row(
                    children: [
                      Expanded(
                        child: _stepperPill(
                          label: '0.5kg',
                          onMinus: () => adjustWeight(-0.5),
                          onPlus: () => adjustWeight(0.5),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _stepperPill(
                          label: '1次',
                          onMinus: () => adjustReps(-1),
                          onPlus: () => adjustReps(1),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // 步進按鍵：- 5kg + / - 5次 +
                  Row(
                    children: [
                      Expanded(
                        child: _stepperPill(
                          label: '5kg',
                          onMinus: () => adjustWeight(-5.0),
                          onPlus: () => adjustWeight(5.0),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _stepperPill(
                          label: '5次',
                          onMinus: () => adjustReps(-5),
                          onPlus: () => adjustReps(5),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // 最近與推薦參考列
                  Row(
                    children: [
                      Text('最近',
                          style:
                              TextStyle(color: Colors.grey[600], fontSize: 13)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(ex.lastRecordText,
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text('推薦',
                          style:
                              TextStyle(color: Colors.grey[600], fontSize: 13)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                            '${(ex.bestWeightKg > 0 ? ex.bestWeightKg : tempWeightKg).toStringAsFixed(0)}kg × 12次',
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // 底部雙按鈕：左「統一剩餘組數」、右「✓ 完成組數」
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF3F4248),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: () {
                              setState(() {
                                for (int j = setIndex;
                                    j < ex.sets.length;
                                    j++) {
                                  if (j == setIndex || !ex.sets[j].completed) {
                                    ex.sets[j].weightKg = tempWeightKg;
                                    ex.sets[j].reps = tempReps;
                                    ex.sets[j].unit = tempUnit;
                                    ex.sets[j].kcal = calcStrengthKcal(
                                        tempWeightKg, tempReps);
                                  }
                                }
                              });
                              Navigator.of(ctx).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('已將此重量與次數統一套用至剩餘未完成組數')),
                              );
                            },
                            child: const Text('統一剩餘組數',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1976D2),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: () {
                              setState(() {
                                targetSet.weightKg = tempWeightKg;
                                targetSet.reps = tempReps;
                                targetSet.unit = tempUnit;
                                targetSet.kcal =
                                    calcStrengthKcal(tempWeightKg, tempReps);
                                targetSet.completed = true;
                                if (tempWeightKg > ex.bestWeightKg) {
                                  targetSet.isNewPR = true;
                                  targetSet.prDiffKg = double.parse(
                                      (tempWeightKg - ex.bestWeightKg)
                                          .toStringAsFixed(1));
                                } else {
                                  targetSet.isNewPR = false;
                                }
                              });
                              Navigator.of(ctx).pop();
                              _startExerciseRestTimer(ex);
                            },
                            icon: const Icon(Icons.check, size: 20),
                            label: const Text('完成組數',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _stepperPill({
    required String label,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
  }) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: onMinus,
            icon: const Icon(Icons.remove, size: 18),
          ),
          Text(label,
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          IconButton(
            onPressed: onPlus,
            icon: const Icon(Icons.add, size: 18),
          ),
        ],
      ),
    );
  }

  // ==================== 新增動作／自訂動作／管理彈窗 ====================

  void _openAddExerciseModal() {
    String selectedMuscle = '全部';
    String selectedEquipment = '全部器材';
    String searchQuery = '';

    final muscles = ['全部', '胸部', '背部', '下半身', '肩膀', '手臂', '核心', '有氧'];
    final equipments = [
      '全部器材',
      '槓鈴',
      '六角槓',
      'W槓／曲槓',
      '啞鈴',
      '史密斯機',
      '掛片式機械',
      '插銷式機械',
      '腿推機',
      '哈克／鐘擺深蹲機',
      '蝴蝶機／反向飛鳥機',
      '臀推機／羅馬椅',
      '雙滑輪多功能訓練機',
      '高位下拉／坐姿划船機',
      '單槓／雙槓輔助機',
      '自體重量／彈力帶',
      '跑步機',
      '登階機',
      '有氧器材',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final filtered = exercisesLibrary.where((ex) {
              final matchMuscle =
                  selectedMuscle == '全部' || ex.muscle == selectedMuscle;
              final matchEquip = selectedEquipment == '全部器材' ||
                  ex.equipment == selectedEquipment;
              final matchQuery = searchQuery.isEmpty ||
                  ex.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
                  ex.equipment
                      .toLowerCase()
                      .contains(searchQuery.toLowerCase());
              return matchMuscle && matchEquip && matchQuery;
            }).toList();

            return DraggableScrollableSheet(
              initialChildSize: 0.88,
              minChildSize: 0.5,
              maxChildSize: 0.95,
              expand: false,
              builder: (_, scrollController) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Column(
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const SizedBox(width: 40),
                          const Text('新增動作',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w800)),
                          IconButton(
                            tooltip: '自訂新增動作／器材',
                            onPressed: () {
                              _openCustomExerciseDialog(
                                onSaved: () => setModalState(() {}),
                              );
                            },
                            icon: const Icon(Icons.add_circle_outline,
                                size: 28, color: Color(0xFF1976D2)),
                          ),
                        ],
                      ),
                      // 搜尋框
                      TextField(
                        decoration: InputDecoration(
                          hintText: '搜尋動作名稱或器材（例如：六角槓、深蹲）',
                          prefixIcon: const Icon(Icons.search),
                          filled: true,
                          fillColor: const Color(0xFFF3F4F6),
                          contentPadding: const EdgeInsets.symmetric(vertical: 0),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onChanged: (val) =>
                            setModalState(() => searchQuery = val),
                      ),
                      const SizedBox(height: 10),
                      // 器材分類下拉 + 肌群分類膠囊
                      SizedBox(
                        height: 38,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3F4F6),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: selectedEquipment,
                                  style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.black,
                                      fontWeight: FontWeight.w600),
                                  items: equipments
                                      .map((eq) => DropdownMenuItem(
                                          value: eq, child: Text(eq)))
                                      .toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setModalState(
                                          () => selectedEquipment = val);
                                    }
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ...muscles.map((m) {
                              final active = selectedMuscle == m;
                              return Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ChoiceChip(
                                  label: Text(m),
                                  selected: active,
                                  selectedColor: const Color(0xFF1F2937),
                                  labelStyle: TextStyle(
                                    color: active ? Colors.white : Colors.black,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                  onSelected: (_) =>
                                      setModalState(() => selectedMuscle = m),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView.separated(
                          controller: scrollController,
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) =>
                              const Divider(height: 1, color: Color(0xFFF3F4F6)),
                          itemBuilder: (_, idx) {
                            final ex = filtered[idx];
                            final timeAgo = formatTimeAgo(ex.lastUsedAtMs);
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 4, horizontal: 4),
                              leading: _equipmentThumbnail(ex.muscle, ex.mode),
                              title: Text(ex.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15)),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${ex.equipment} · 休息 ${ex.restSec}s',
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600])),
                                  if (timeAgo.isNotEmpty)
                                    Text(timeAgo,
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF6B7280),
                                            fontWeight: FontWeight.w600)),
                                ],
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (ex.isCustom)
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline,
                                          size: 20, color: Colors.redAccent),
                                      onPressed: () {
                                        setState(() {
                                          exercisesLibrary.removeWhere(
                                              (item) => item.id == ex.id);
                                        });
                                        _saveLocalData();
                                        setModalState(() {});
                                      },
                                    ),
                                  const Icon(Icons.add_circle,
                                      color: Color(0xFF1976D2), size: 26),
                                ],
                              ),
                              onTap: () {
                                _addExerciseToWorkout(ex);
                                Navigator.of(ctx).pop();
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  void _openCustomExerciseDialog({required VoidCallback onSaved}) {
    final nameCtrl = TextEditingController();
    final equipCtrl = TextEditingController(text: '自訂器材');
    String muscle = '胸部';
    String mode = 'strength';
    int restSec = 90;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDlgState) {
            return AlertDialog(
              title: const Text('自訂新增動作／器材',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(labelText: '動作名稱'),
                    ),
                    TextField(
                      controller: equipCtrl,
                      decoration: const InputDecoration(labelText: '器材名稱'),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: muscle,
                      decoration: const InputDecoration(labelText: '肌群分類'),
                      items: ['胸部', '背部', '下半身', '肩膀', '手臂', '核心', '有氧']
                          .map((m) =>
                              DropdownMenuItem(value: m, child: Text(m)))
                          .toList(),
                      onChanged: (v) => setDlgState(() => muscle = v ?? '胸部'),
                    ),
                    DropdownButtonFormField<String>(
                      value: mode,
                      decoration: const InputDecoration(labelText: '記錄模式'),
                      items: const [
                        DropdownMenuItem(
                            value: 'strength', child: Text('重訓（重量 × 次數）')),
                        DropdownMenuItem(
                            value: 'treadmill',
                            child: Text('跑步機（時間 + 速度 + 斜坡）')),
                      ],
                      onChanged: (v) =>
                          setDlgState(() => mode = v ?? 'strength'),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('預設休息秒數：'),
                        Row(
                          children: [
                            IconButton(
                              onPressed: () => setDlgState(() =>
                                  restSec = (restSec - 15).clamp(15, 300)),
                              icon: const Icon(Icons.remove_circle_outline),
                            ),
                            Text('${restSec}s',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            IconButton(
                              onPressed: () => setDlgState(() =>
                                  restSec = (restSec + 15).clamp(15, 300)),
                              icon: const Icon(Icons.add_circle_outline),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('取消'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final n = nameCtrl.text.trim();
                    if (n.isEmpty) return;
                    final newDef = ExerciseDef(
                      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
                      name: n,
                      muscle: muscle,
                      equipment: equipCtrl.text.trim().isEmpty
                          ? '自訂器材'
                          : equipCtrl.text.trim(),
                      mode: mode,
                      restSec: restSec,
                      isCustom: true,
                    );
                    setState(() {
                      exercisesLibrary.insert(0, newDef);
                    });
                    _saveLocalData();
                    onSaved();
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('儲存動作'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ==================== 器材小示意圖 ====================

  Widget _equipmentThumbnail(String muscle, String mode) {
    IconData icon = Icons.fitness_center_rounded;
    Color bg = const Color(0xFFEFF6FF);
    Color fg = const Color(0xFF1D4ED8);

    if (mode == 'treadmill' || muscle == '有氧') {
      icon = Icons.directions_run_rounded;
      bg = const Color(0xFFECFDF5);
      fg = const Color(0xFF047857);
    } else if (muscle == '下半身') {
      icon = Icons.accessibility_new_rounded;
      bg = const Color(0xFFFEF3C7);
      fg = const Color(0xFFB45309);
    } else if (muscle == '背部') {
      icon = Icons.rowing_rounded;
      bg = const Color(0xFFF3E8FF);
      fg = const Color(0xFF6D28D9);
    } else if (muscle == '核心') {
      icon = Icons.self_improvement_rounded;
      bg = const Color(0xFFFFE4E6);
      fg = const Color(0xFFBE123C);
    }

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: fg, size: 24),
    );
  }

  // ==================== 主畫面 Build ====================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // 頂部固定黑底總覽列
            _buildTopDarkHeader(),
            // 倒數結束橫幅通知
            if (showRestDoneBanner)
              Container(
                width: double.infinity,
                color: const Color(0xFF16A34A),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    const Icon(Icons.notifications_active,
                        color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        '休息時間已到！可以開始下一組了',
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => showRestDoneBanner = false),
                      child: const Icon(Icons.close,
                          color: Colors.white, size: 18),
                    ),
                  ],
                ),
              ),
            // 中段：單頁上下捲動（首頁視圖 或 訓練中視圖）
            Expanded(
              child: viewMode == 'home'
                  ? _buildHomeOverviewScroll()
                  : _buildWorkoutScroll(),
            ),
            // 底部 4 大快捷列與同頁展開面板
            _buildBottomQuickBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopDarkHeader() {
    return Container(
      color: const Color(0xFF18191B),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    viewMode == 'home'
                        ? Icons.home_rounded
                        : Icons.timer_outlined,
                    color: Colors.white70,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    viewMode == 'home'
                        ? '訓練首頁總覽'
                        : '運動 ${formatDurationHeader(workoutElapsedSec)}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              if (viewMode == 'workout')
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1976D2),
                    foregroundColor: Colors.white,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: _finishWorkoutRitual,
                  child: const Text('完成',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                )
              else
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white38),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  ),
                  onPressed: () => setState(() => viewMode = 'workout'),
                  child: const Text('返回訓練'),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                '${totalCompletedVolumeKg.toStringAsFixed(0)} kg',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800),
              ),
              const SizedBox(width: 14),
              Text(
                '$totalCompletedKcal kcal',
                style: const TextStyle(
                    color: Color(0xFF60A5FA),
                    fontSize: 18,
                    fontWeight: FontWeight.w800),
              ),
              const SizedBox(width: 14),
              Text(
                '$totalCompletedSets 組數',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==================== 訓練進行中單頁捲動列表 ====================

  Widget _buildWorkoutScroll() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
      children: [
        ...activeWorkout.asMap().entries.map((entry) {
          final idx = entry.key;
          final ex = entry.value;
          return _buildExerciseCard(ex, idx);
        }),
        const SizedBox(height: 8),
        // 清單最下方醒目的「+ 新增動作」大按鈕
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1F2937),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: _openAddExerciseModal,
            icon: const Icon(Icons.add_rounded, size: 24),
            label: const Text('新增動作',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Widget _buildExerciseCard(ActiveExercise ex, int exIndex) {
    final bool isRestingThis = restingInstanceId == ex.instanceId;
    int exTotalKcal = 0;
    if (ex.mode == 'strength') {
      for (final s in ex.sets) {
        if (s.completed) exTotalKcal += s.kcal;
      }
    } else if (ex.cardioCompleted) {
      exTotalKcal = ex.cardioKcal;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 標題列：小示意圖 + 動作名稱 + 刪除動作
          Row(
            children: [
              _equipmentThumbnail(ex.muscle, ex.mode),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ex.name,
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text('${ex.equipment} · ${ex.muscle} · $exTotalKcal kcal',
                        style:
                            TextStyle(fontSize: 12, color: Colors.grey[600])),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                onPressed: () {
                  setState(() {
                    if (restingInstanceId == ex.instanceId) _stopRestTimer();
                    activeWorkout.removeAt(exIndex);
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 6),
          // 上次紀錄提醒
          Text('上次：${ex.lastRecordText}',
              style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          const SizedBox(height: 8),
          // 卡片內專屬休息倒數與秒數微調
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isRestingThis
                  ? const Color(0xFFDBEAFE)
                  : const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(Icons.timer,
                    size: 16,
                    color: isRestingThis
                        ? const Color(0xFF1D4ED8)
                        : Colors.grey[700]),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    isRestingThis
                        ? '組間倒數中：${formatSec(restRemainingSec)}'
                        : '專屬休息：${formatSec(ex.restSec)} (教練建議 ${ex.coachSuggestSec}s)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isRestingThis
                          ? const Color(0xFF1D4ED8)
                          : Colors.grey[800],
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => _updateExerciseRestSec(ex, ex.restSec - 15),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Text('-15s',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ),
                InkWell(
                  onTap: () => _updateExerciseRestSec(ex, ex.restSec + 15),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Text('+15s',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ),
                if (isRestingThis)
                  InkWell(
                    onTap: _stopRestTimer,
                    child: const Padding(
                      padding: EdgeInsets.only(left: 6),
                      child: Text('跳過',
                          style: TextStyle(
                              fontSize: 12,
                              color: Colors.redAccent,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
              ],
            ),
          ),
          if (isRestingThis) ...[
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: restTotalSec > 0
                  ? (restRemainingSec / restTotalSec).clamp(0.0, 1.0)
                  : 0,
              minHeight: 5,
              borderRadius: BorderRadius.circular(4),
              color: const Color(0xFF1976D2),
              backgroundColor: const Color(0xFFBFDBFE),
            ),
          ],
          const SizedBox(height: 10),
          // 依模式顯示：重訓組數列表 OR 跑步機參數
          if (ex.mode == 'strength') ...[
            ...ex.sets.asMap().entries.map((sEntry) {
              final sIdx = sEntry.key;
              final s = sEntry.value;
              final dispW = s.unit == 'kg'
                  ? '${s.weightKg.toStringAsFixed(s.weightKg % 1 == 0 ? 0 : 1)} kg'
                  : '${kgToLbs(s.weightKg).toStringAsFixed(0)} lbs';

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    // 組別編號
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('${sIdx + 1}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 13)),
                    ),
                    const SizedBox(width: 8),
                    // 每組獨立 kg / lbs 切換
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          s.unit = s.unit == 'kg' ? 'lbs' : 'kg';
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5E7EB),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(s.unit.toUpperCase(),
                            style: const TextStyle(
                                fontSize: 11, fontWeight: FontWeight.w800)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // 重量與次數（點擊開啟微調面板）
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _openSetEditorModal(ex, sIdx),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 7),
                          decoration: BoxDecoration(
                            color: s.completed
                                ? const Color(0xFFEFF6FF)
                                : const Color(0xFFF9FAFB),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: s.completed
                                    ? const Color(0xFF93C5FD)
                                    : const Color(0xFFE5E7EB)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(dispW,
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800)),
                              Text('${s.reps} 次',
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700)),
                              Text('${s.kcal} kcal',
                                  style: TextStyle(
                                      fontSize: 11, color: Colors.grey[600])),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (s.isNewPR)
                      Container(
                        margin: const EdgeInsets.only(left: 4),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text('PR',
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFFB45309))),
                      ),
                    const SizedBox(width: 6),
                    // 完成勾選框
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          s.completed = !s.completed;
                          s.kcal = calcStrengthKcal(s.weightKg, s.reps);
                          if (s.completed && s.weightKg > ex.bestWeightKg) {
                            s.isNewPR = true;
                            s.prDiffKg = double.parse(
                                (s.weightKg - ex.bestWeightKg)
                                    .toStringAsFixed(1));
                          } else {
                            s.isNewPR = false;
                          }
                        });
                        if (s.completed) {
                          _startExerciseRestTimer(ex);
                        }
                      },
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: s.completed
                              ? const Color(0xFF1976D2)
                              : const Color(0xFFE5E7EB),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.check,
                            size: 18,
                            color: s.completed ? Colors.white : Colors.grey),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 6),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      final last = ex.sets.isNotEmpty
                          ? ex.sets.last
                          : SetRecord(weightKg: 20, reps: 12);
                      ex.sets.add(SetRecord(
                        weightKg: last.weightKg,
                        reps: last.reps,
                        unit: last.unit,
                        kcal: calcStrengthKcal(last.weightKg, last.reps),
                      ));
                    });
                  },
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('加一組', style: TextStyle(fontSize: 13)),
                ),
                if (ex.sets.length > 1)
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        ex.sets.removeLast();
                      });
                    },
                    icon: const Icon(Icons.remove, size: 16, color: Colors.grey),
                    label: const Text('減一組',
                        style: TextStyle(fontSize: 13, color: Colors.grey)),
                  ),
              ],
            ),
          ] else ...[
            // 跑步機／有氧設定列
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _cardioAdjustBox(
                  label: '時間 (分)',
                  val: '${ex.minutes}',
                  onMinus: () => setState(() {
                    ex.minutes = (ex.minutes - 5).clamp(1, 180);
                    ex.cardioKcal = calcTreadmillKcal(
                        ex.speedKmh, ex.inclinePct, ex.minutes);
                  }),
                  onPlus: () => setState(() {
                    ex.minutes = (ex.minutes + 5).clamp(1, 180);
                    ex.cardioKcal = calcTreadmillKcal(
                        ex.speedKmh, ex.inclinePct, ex.minutes);
                  }),
                ),
                _cardioAdjustBox(
                  label: '速度 (km/h)',
                  val: ex.speedKmh.toStringAsFixed(1),
                  onMinus: () => setState(() {
                    ex.speedKmh =
                        double.parse((ex.speedKmh - 0.5).clamp(0.5, 25.0).toStringAsFixed(1));
                    ex.cardioKcal = calcTreadmillKcal(
                        ex.speedKmh, ex.inclinePct, ex.minutes);
                  }),
                  onPlus: () => setState(() {
                    ex.speedKmh =
                        double.parse((ex.speedKmh + 0.5).clamp(0.5, 25.0).toStringAsFixed(1));
                    ex.cardioKcal = calcTreadmillKcal(
                        ex.speedKmh, ex.inclinePct, ex.minutes);
                  }),
                ),
                _cardioAdjustBox(
                  label: '斜坡 (%)',
                  val: ex.inclinePct.toStringAsFixed(1),
                  onMinus: () => setState(() {
                    ex.inclinePct =
                        double.parse((ex.inclinePct - 1.0).clamp(0.0, 30.0).toStringAsFixed(1));
                    ex.cardioKcal = calcTreadmillKcal(
                        ex.speedKmh, ex.inclinePct, ex.minutes);
                  }),
                  onPlus: () => setState(() {
                    ex.inclinePct =
                        double.parse((ex.inclinePct + 1.0).clamp(0.0, 30.0).toStringAsFixed(1));
                    ex.cardioKcal = calcTreadmillKcal(
                        ex.speedKmh, ex.inclinePct, ex.minutes);
                  }),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: ex.cardioCompleted
                      ? const Color(0xFF16A34A)
                      : const Color(0xFFE5E7EB),
                  foregroundColor:
                      ex.cardioCompleted ? Colors.white : Colors.black87,
                ),
                onPressed: () {
                  setState(() {
                    ex.cardioCompleted = !ex.cardioCompleted;
                    ex.cardioKcal = calcTreadmillKcal(
                        ex.speedKmh, ex.inclinePct, ex.minutes);
                  });
                  if (ex.cardioCompleted) _startExerciseRestTimer(ex);
                },
                icon: const Icon(Icons.check_circle_outline),
                label: Text(ex.cardioCompleted
                    ? '已完成有氧 (${ex.cardioKcal} kcal)'
                    : '標記完成 (${ex.cardioKcal} kcal)'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _cardioAdjustBox({
    required String label,
    required String val,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
  }) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[700])),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                GestureDetector(
                    onTap: onMinus, child: const Icon(Icons.remove, size: 16)),
                Text(val,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800)),
                GestureDetector(
                    onTap: onPlus, child: const Icon(Icons.add, size: 16)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ==================== 回到首頁總覽視圖 ====================

  Widget _buildHomeOverviewScroll() {
    final progressRatio =
        ((currentWeightKg - 60) / (targetWeightKg - 60)).clamp(0.0, 1.0);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 體重目標進度卡
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('增肌體重進度',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  Text(
                      '${currentWeightKg.toStringAsFixed(1)} → ${targetWeightKg.toStringAsFixed(1)} kg',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1976D2))),
                ],
              ),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: progressRatio,
                minHeight: 10,
                borderRadius: BorderRadius.circular(8),
                backgroundColor: const Color(0xFFE5E7EB),
                color: const Color(0xFF1976D2),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // 一鍵載入整套課表
        const Text('我的整套課表（一鍵開始）',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        ...savedRoutines.map((r) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.name,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 2),
                        Text('共 ${r.exercisesTemplate.length} 個動作',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey[600])),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1976D2),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _loadRoutineIntoWorkout(r),
                    child: const Text('開始訓練'),
                  ),
                ],
              ),
            )),
        const SizedBox(height: 14),
        // 最近完成紀錄
        const Text('已完成訓練紀錄',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        if (completedSessions.isEmpty)
          const Text('尚無已完成紀錄，快開始第一趟訓練吧！',
              style: TextStyle(color: Colors.grey)),
        ...completedSessions.take(10).map((s) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(s.dateStr,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text('${s.totalKcal} kcal',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1976D2))),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                      '總訓練量 ${s.totalVolumeKg.toStringAsFixed(0)} kg · 完成 ${s.totalSets} 組',
                      style: TextStyle(fontSize: 13, color: Colors.grey[700])),
                ],
              ),
            )),
      ],
    );
  }

  // ==================== 底部 4 大快捷列與同頁展開面板 ====================

  Widget _buildBottomQuickBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, -2)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (activeBottomPanel != 'none') _buildExpandedBottomPanel(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _bottomTabItem(Icons.bookmark_border, '整套課表', 'routines'),
                _bottomTabItem(Icons.history, '上次器材', 'presets'),
                _bottomTabItem(Icons.add_circle_outline, '新增動作', 'add'),
                _bottomTabItem(Icons.settings_outlined, '個人設定', 'settings'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomTabItem(IconData icon, String label, String key) {
    final isSelected = activeBottomPanel == key;
    return GestureDetector(
      onTap: () {
        if (key == 'add') {
          _openAddExerciseModal();
          return;
        }
        setState(() {
          activeBottomPanel = isSelected ? 'none' : key;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEFF6FF) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 22,
                color: isSelected ? const Color(0xFF1976D2) : Colors.grey[700]),
            const SizedBox(height: 2),
            Text(label,
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? const Color(0xFF1976D2)
                        : Colors.grey[700])),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandedBottomPanel() {
    return Container(
      constraints: const BoxConstraints(maxHeight: 280),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  activeBottomPanel == 'routines'
                      ? '整套課表管理'
                      : activeBottomPanel == 'presets'
                          ? '上次做過的器材與紀錄'
                          : '個人體重、提醒與本機備份',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w800),
                ),
                IconButton(
                  icon: const Icon(Icons.keyboard_arrow_down),
                  onPressed: () => setState(() => activeBottomPanel = 'none'),
                ),
              ],
            ),
            if (activeBottomPanel == 'routines') ...[
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _saveCurrentWorkoutAsRoutine,
                  icon: const Icon(Icons.save_alt),
                  label: const Text('將目前這套動作存為新課表'),
                ),
              ),
              const SizedBox(height: 8),
              ...savedRoutines.map((r) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(r.name,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${r.exercisesTemplate.length} 個動作'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextButton(
                          onPressed: () => _loadRoutineIntoWorkout(r),
                          child: const Text('載入'),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 18),
                          onPressed: () {
                            setState(() {
                              savedRoutines.removeWhere((x) => x.id == r.id);
                            });
                            _saveLocalData();
                          },
                        ),
                      ],
                    ),
                  )),
            ] else if (activeBottomPanel == 'presets') ...[
              if (lastExerciseRecord.isEmpty)
                const Text('完成一次訓練後，這裡會自動列出你最近用過的器材與組數！',
                    style: TextStyle(fontSize: 13, color: Colors.grey)),
              ...lastExerciseRecord.entries.map((entry) {
                final def = exercisesLibrary.firstWhere(
                  (e) => e.id == entry.key,
                  orElse: () => ExerciseDef(
                      id: entry.key,
                      name: entry.key,
                      muscle: '',
                      equipment: '',
                      mode: 'strength',
                      restSec: 90),
                );
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(def.name,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('上次：${entry.value}'),
                  trailing: ElevatedButton(
                    onPressed: () {
                      _addExerciseToWorkout(def);
                      setState(() => activeBottomPanel = 'none');
                    },
                    child: const Text('加入'),
                  ),
                );
              }),
            ] else if (activeBottomPanel == 'settings') ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('目前體重：${currentWeightKg.toStringAsFixed(1)} kg'),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          setState(() => currentWeightKg =
                              double.parse((currentWeightKg - 0.5).clamp(30, 200).toStringAsFixed(1)));
                          _saveLocalData();
                        },
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() => currentWeightKg =
                              double.parse((currentWeightKg + 0.5).clamp(30, 200).toStringAsFixed(1)));
                          _saveLocalData();
                        },
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('目標體重：${targetWeightKg.toStringAsFixed(1)} kg'),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          setState(() => targetWeightKg =
                              double.parse((targetWeightKg - 0.5).clamp(30, 200).toStringAsFixed(1)));
                          _saveLocalData();
                        },
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() => targetWeightKg =
                              double.parse((targetWeightKg + 0.5).clamp(30, 200).toStringAsFixed(1)));
                          _saveLocalData();
                        },
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                ],
              ),
              SwitchListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: const Text('倒數結束提示音'),
                value: soundEnabled,
                onChanged: (v) {
                  setState(() => soundEnabled = v);
                  _saveLocalData();
                },
              ),
              SwitchListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: const Text('倒數結束震動提醒'),
                value: vibrationEnabled,
                onChanged: (v) {
                  setState(() => vibrationEnabled = v);
                  _saveLocalData();
                },
              ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final backup = jsonEncode({
                          'currentWeightKg': currentWeightKg,
                          'targetWeightKg': targetWeightKg,
                          'exerciseRestMemory': exerciseRestMemory,
                          'lastExerciseRecord': lastExerciseRecord,
                          'bestPRRecord': bestPRRecord,
                          'savedRoutines':
                              savedRoutines.map((e) => e.toJson()).toList(),
                          'completedSessions':
                              completedSessions.map((e) => e.toJson()).toList(),
                        });
                        await Clipboard.setData(ClipboardData(text: backup));
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('已將全部本機訓練紀錄複製到剪貼簿（JSON 備份）')),
                          );
                        }
                      },
                      child: const Text('複製備份 JSON'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _openRestoreBackupDialog,
                      child: const Text('貼上還原資料'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _saveCurrentWorkoutAsRoutine() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('儲存整套課表'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(hintText: '輸入課表名稱（例如：背腿＋爬坡）'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('取消')),
          ElevatedButton(
            onPressed: () {
              final name = ctrl.text.trim();
              if (name.isEmpty) return;
              final template = activeWorkout.map((ex) => ex.toJson()).toList();
              setState(() {
                savedRoutines.add(SavedRoutine(
                  id: 'routine_${DateTime.now().millisecondsSinceEpoch}',
                  name: name,
                  exercisesTemplate: template,
                ));
              });
              _saveLocalData();
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text('已儲存課表「$name」')));
            },
            child: const Text('儲存'),
          ),
        ],
      ),
    );
  }

  void _openRestoreBackupDialog() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('貼上 JSON 還原紀錄'),
        content: TextField(
          controller: ctrl,
          maxLines: 4,
          decoration: const InputDecoration(hintText: '貼上先前備份的 JSON 文字'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('取消')),
          ElevatedButton(
            onPressed: () {
              try {
                final data = jsonDecode(ctrl.text.trim()) as Map<String, dynamic>;
                setState(() {
                  currentWeightKg =
                      (data['currentWeightKg'] ?? currentWeightKg).toDouble();
                  targetWeightKg =
                      (data['targetWeightKg'] ?? targetWeightKg).toDouble();
                  if (data['exerciseRestMemory'] != null) {
                    exerciseRestMemory =
                        Map<String, int>.from(data['exerciseRestMemory']);
                  }
                  if (data['lastExerciseRecord'] != null) {
                    lastExerciseRecord =
                        Map<String, String>.from(data['lastExerciseRecord']);
                  }
                  if (data['bestPRRecord'] != null) {
                    bestPRRecord = (data['bestPRRecord'] as Map<String, dynamic>)
                        .map((k, v) => MapEntry(k, (v as num).toDouble()));
                  }
                });
                _saveLocalData();
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('資料還原成功！')),
                );
              } catch (_) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('JSON 格式不正確，請確認完整複製後再貼上')),
                );
              }
            },
            child: const Text('還原'),
          ),
        ],
      ),
    );
  }

  // ==================== 預設課表與 68 個動作庫 ====================

  List<SavedRoutine> _defaultRoutines() {
    return [
      SavedRoutine(
        id: 'default_1',
        name: '背腿複合＋跑步機爬坡',
        exercisesTemplate: [
          {
            'exerciseId': 'bk_02',
            'name': '窄握 V 把高位下拉',
            'muscle': '背部',
            'equipment': '高位下拉／坐姿划船機',
            'mode': 'strength',
            'restSec': 90,
            'sets': [
              {'weightKg': 40.0, 'reps': 12, 'unit': 'kg'},
              {'weightKg': 40.0, 'reps': 12, 'unit': 'kg'},
              {'weightKg': 40.0, 'reps': 12, 'unit': 'kg'},
            ],
          },
          {
            'exerciseId': 'lg_02',
            'name': '六角槓硬舉',
            'muscle': '下半身',
            'equipment': '六角槓',
            'mode': 'strength',
            'restSec': 150,
            'sets': [
              {'weightKg': 60.0, 'reps': 10, 'unit': 'kg'},
              {'weightKg': 60.0, 'reps': 10, 'unit': 'kg'},
              {'weightKg': 60.0, 'reps': 10, 'unit': 'kg'},
            ],
          },
          {
            'exerciseId': 'lg_05',
            'name': '45度腿推機',
            'muscle': '下半身',
            'equipment': '腿推機',
            'mode': 'strength',
            'restSec': 150,
            'sets': [
              {'weightKg': 80.0, 'reps': 12, 'unit': 'kg'},
              {'weightKg': 80.0, 'reps': 12, 'unit': 'kg'},
              {'weightKg': 80.0, 'reps': 12, 'unit': 'kg'},
            ],
          },
          {
            'exerciseId': 'ca_01',
            'name': '跑步機（爬坡／慢跑）',
            'muscle': '有氧',
            'equipment': '跑步機',
            'mode': 'treadmill',
            'restSec': 60,
            'minutes': 15,
            'speedKmh': 6.0,
            'inclinePct': 8.0,
          },
        ],
      ),
    ];
  }

  List<ExerciseDef> _defaultExercisesLibrary() {
    const rawList = [
      ['ch_01', '平板槓鈴臥推', '胸部', '槓鈴', 'strength', 150],
      ['ch_02', '上斜槓鈴臥推', '胸部', '槓鈴', 'strength', 150],
      ['ch_03', '平板啞鈴臥推', '胸部', '啞鈴', 'strength', 120],
      ['ch_04', '上斜啞鈴臥推', '胸部', '啞鈴', 'strength', 120],
      ['ch_05', '掛片式上斜胸推', '胸部', '掛片式機械', 'strength', 120],
      ['ch_06', '掛片式平板胸推', '胸部', '掛片式機械', 'strength', 120],
      ['ch_07', '坐姿機械胸推', '胸部', '插銷式機械', 'strength', 90],
      ['ch_08', '史密斯上斜臥推', '胸部', '史密斯機', 'strength', 120],
      ['ch_09', '蝴蝶機夾胸', '胸部', '蝴蝶機／反向飛鳥機', 'strength', 90],
      ['ch_10', '雙滑輪高位夾胸', '胸部', '雙滑輪多功能訓練機', 'strength', 90],
      ['ch_11', '雙滑輪中／低位夾胸', '胸部', '雙滑輪多功能訓練機', 'strength', 90],
      ['ch_12', '雙槓胸肌撐體（Dips）', '胸部', '單槓／雙槓輔助機', 'strength', 120],
      ['bk_01', '寬握高位下拉', '背部', '高位下拉／坐姿划船機', 'strength', 90],
      ['bk_02', '窄握 V 把高位下拉', '背部', '高位下拉／坐姿划船機', 'strength', 90],
      ['bk_03', '反握高位下拉', '背部', '高位下拉／坐姿划船機', 'strength', 90],
      ['bk_04', '坐姿滑輪划船', '背部', '高位下拉／坐姿划船機', 'strength', 90],
      ['bk_05', '掛片式高拉機（單邊／雙邊）', '背部', '掛片式機械', 'strength', 120],
      ['bk_06', '掛片式坐姿划船機', '背部', '掛片式機械', 'strength', 120],
      ['bk_07', '槓鈴俯身划船', '背部', '槓鈴', 'strength', 150],
      ['bk_08', '啞鈴單臂划船', '背部', '啞鈴', 'strength', 90],
      ['bk_09', 'T字槓划船', '背部', '掛片式機械', 'strength', 120],
      ['bk_10', '引體向上（自重／輔助）', '背部', '單槓／雙槓輔助機', 'strength', 120],
      ['bk_11', '滑輪直臂下壓', '背部', '雙滑輪多功能訓練機', 'strength', 60],
      ['bk_12', '滑輪臉拉（Face Pull）', '背部', '雙滑輪多功能訓練機', 'strength', 60],
      ['bk_13', '羅馬椅背伸展', '背部', '臀推機／羅馬椅', 'strength', 60],
      ['lg_01', '槓鈴深蹲', '下半身', '槓鈴', 'strength', 180],
      ['lg_02', '六角槓硬舉', '下半身', '六角槓', 'strength', 150],
      ['lg_03', '傳統槓鈴硬舉', '下半身', '槓鈴', 'strength', 180],
      ['lg_04', '羅馬尼亞硬舉（RDL）', '下半身', '槓鈴', 'strength', 150],
      ['lg_05', '45度腿推機', '下半身', '腿推機', 'strength', 150],
      ['lg_06', '水平腿推機', '下半身', '腿推機', 'strength', 120],
      ['lg_07', '哈克深蹲機', '下半身', '哈克／鐘擺深蹲機', 'strength', 150],
      ['lg_08', '史密斯保加利亞分腿蹲', '下半身', '史密斯機', 'strength', 120],
      ['lg_09', '啞鈴保加利亞分腿蹲', '下半身', '啞鈴', 'strength', 120],
      ['lg_10', '臀推機（Hip Thrust）', '下半身', '臀推機／羅馬椅', 'strength', 120],
      ['lg_11', '坐姿腿屈伸（Leg Extension）', '下半身', '插銷式機械', 'strength', 90],
      ['lg_12', '俯臥腿彎舉（Lying Leg Curl）', '下半身', '插銷式機械', 'strength', 90],
      ['lg_13', '坐姿腿彎舉', '下半身', '插銷式機械', 'strength', 90],
      ['lg_14', '大腿內收機／外展機', '下半身', '插銷式機械', 'strength', 60],
      ['lg_15', '站姿／坐姿提踵（小腿）', '下半身', '插銷式機械', 'strength', 60],
      ['sh_01', '坐姿啞鈴肩推', '肩膀', '啞鈴', 'strength', 120],
      ['sh_02', '站姿槓鈴肩推', '肩膀', '槓鈴', 'strength', 150],
      ['sh_03', '機械式肩推（插銷／掛片）', '肩膀', '插銷式機械', 'strength', 90],
      ['sh_04', '史密斯坐姿肩推', '肩膀', '史密斯機', 'strength', 120],
      ['sh_05', '啞鈴側平舉', '肩膀', '啞鈴', 'strength', 60],
      ['sh_06', '滑輪單臂側平舉', '肩膀', '雙滑輪多功能訓練機', 'strength', 60],
      ['sh_07', '機械側平舉', '肩膀', '插銷式機械', 'strength', 60],
      ['sh_08', '蝴蝶機反向飛鳥', '肩膀', '蝴蝶機／反向飛鳥機', 'strength', 60],
      ['sh_09', '啞鈴俯身飛鳥', '肩膀', '啞鈴', 'strength', 60],
      ['sh_10', 'W槓直立划船', '肩膀', 'W槓／曲槓', 'strength', 90],
      ['ar_01', '槓鈴二頭彎舉', '手臂', '槓鈴', 'strength', 90],
      ['ar_02', 'W槓二頭彎舉', '手臂', 'W槓／曲槓', 'strength', 90],
      ['ar_03', '啞鈴交替彎舉', '手臂', '啞鈴', 'strength', 60],
      ['ar_04', '啞鈴槌式彎舉', '手臂', '啞鈴', 'strength', 60],
      ['ar_05', '牧師椅彎舉（機械／W槓）', '手臂', '插銷式機械', 'strength', 60],
      ['ar_06', '滑輪繩索二頭彎舉', '手臂', '雙滑輪多功能訓練機', 'strength', 60],
      ['ar_07', '滑輪繩索三頭下壓', '手臂', '雙滑輪多功能訓練機', 'strength', 60],
      ['ar_08', '滑輪直桿／V把三頭下壓', '手臂', '雙滑輪多功能訓練機', 'strength', 60],
      ['ar_09', 'W槓仰臥臂屈伸（碎顱者）', '手臂', 'W槓／曲槓', 'strength', 90],
      ['ar_10', '啞鈴頸後臂屈伸', '手臂', '啞鈴', 'strength', 60],
      ['ar_11', '坐姿機械三頭下壓', '手臂', '插銷式機械', 'strength', 60],
      ['co_01', '捲腹機（腹部訓練機）', '核心', '插銷式機械', 'strength', 60],
      ['co_02', '滑輪跪姿捲腹', '核心', '雙滑輪多功能訓練機', 'strength', 60],
      ['co_03', '懸垂舉腿／羅馬椅舉腿', '核心', '單槓／雙槓輔助機', 'strength', 60],
      ['co_04', '棒式（Plank）', '核心', '自體重量／彈力帶', 'time', 45],
      ['ca_01', '跑步機（爬坡／慢跑）', '有氧', '跑步機', 'treadmill', 60],
      ['ca_02', '登階機（StairMaster）', '有氧', '登階機', 'cardio', 60],
      ['ca_03', '滑步機／飛輪／划船機', '有氧', '有氧器材', 'cardio', 60],
    ];

    return rawList
        .map((e) => ExerciseDef(
              id: e[0] as String,
              name: e[1] as String,
              muscle: e[2] as String,
              equipment: e[3] as String,
              mode: e[4] as String,
              restSec: e[5] as int,
            ))
        .toList();
  }
}
