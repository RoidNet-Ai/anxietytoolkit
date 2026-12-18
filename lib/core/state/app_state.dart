import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../billing/gating.dart';
import '../data/tools.dart';

final prefsProvider = Provider<SharedPreferences>(
    (_) => throw UnimplementedError('override in main()'));

/// One written entry: which exercise it belongs to, the answers, and when.
class Entry {
  const Entry({
    required this.exerciseId,
    required this.date,
    required this.values,
    this.id = '',
  });

  /// Stable identity so an entry can be edited or deleted by name without
  /// touching any other entry. Older saved entries get a deterministic id.
  final String id;
  final String exerciseId;
  final String date;
  final List<String> values;

  String get stableId => id.isNotEmpty
      ? id
      : '$exerciseId|$date|${values.join('|').hashCode}';

  Map<String, dynamic> toJson() => {
        'id': stableId,
        'exerciseId': exerciseId,
        'date': date,
        'values': values,
      };

  static Entry fromJson(Map<String, dynamic> j) => Entry(
        id: j['id'] as String? ?? '',
        exerciseId: j['exerciseId'] as String? ?? '',
        date: j['date'] as String? ?? '',
        values: ((j['values'] as List?) ?? const []).map((e) => '$e').toList(),
      );
}

/// Everything the app remembers. The entries are the record a person can read
/// back in a calm hour, so they are stored whole, not summarised.
class ToolkitState {
  const ToolkitState({
    this.themeCode = 'system',
    this.localeCode = 'system',
    this.onboarded = false,
    this.disclaimerAccepted = false,
    this.paywallShown = false,
    this.entries = const <Entry>[],
    this.readLessons = const <int>[],
    this.rewardedExtra = 0,
    this.rewardedUnlockedLessons = const <int>[],
    this.seenGuides = const <String>[],
    this.breathingSessions = 0,
    this.breathingSeconds = 0,
    this.panicFreeDays = 0,
    this.lastCheckIn = '',
    this.vibration = true,
  });

  final String themeCode;
  final String localeCode;
  final bool onboarded;
  final bool disclaimerAccepted;
  final bool paywallShown;
  final List<Entry> entries;
  final List<int> readLessons;
  final int rewardedExtra;
  final List<int> rewardedUnlockedLessons;
  final List<String> seenGuides;
  final int breathingSessions;
  final int breathingSeconds;

  /// Days the person marked as no panic. A count of good days, not a streak
  /// that punishes a bad one.
  final int panicFreeDays;
  final String lastCheckIn;

  /// Gentle haptic pulse with each breathing phase; clear off switch
  /// on the breathing and panic screens.
  final bool vibration;

  List<Entry> entriesFor(String exerciseId) =>
      entries.where((e) => e.exerciseId == exerciseId).toList().reversed.toList();

  bool checkedInToday(String day) => lastCheckIn == day;

  ToolkitState copyWith({
    String? themeCode,
    String? localeCode,
    bool? onboarded,
    bool? disclaimerAccepted,
    bool? paywallShown,
    List<Entry>? entries,
    List<int>? readLessons,
    int? rewardedExtra,
    List<int>? rewardedUnlockedLessons,
    List<String>? seenGuides,
    int? breathingSessions,
    int? breathingSeconds,
    int? panicFreeDays,
    String? lastCheckIn,
    bool? vibration,
  }) =>
      ToolkitState(
        themeCode: themeCode ?? this.themeCode,
        localeCode: localeCode ?? this.localeCode,
        onboarded: onboarded ?? this.onboarded,
        disclaimerAccepted: disclaimerAccepted ?? this.disclaimerAccepted,
        paywallShown: paywallShown ?? this.paywallShown,
        entries: entries ?? this.entries,
        readLessons: readLessons ?? this.readLessons,
        rewardedExtra: rewardedExtra ?? this.rewardedExtra,
        rewardedUnlockedLessons:
            rewardedUnlockedLessons ?? this.rewardedUnlockedLessons,
        seenGuides: seenGuides ?? this.seenGuides,
        breathingSessions: breathingSessions ?? this.breathingSessions,
        breathingSeconds: breathingSeconds ?? this.breathingSeconds,
        panicFreeDays: panicFreeDays ?? this.panicFreeDays,
        lastCheckIn: lastCheckIn ?? this.lastCheckIn,
        vibration: vibration ?? this.vibration,
      );

  Map<String, dynamic> toJson() => {
        'themeCode': themeCode,
        'localeCode': localeCode,
        'onboarded': onboarded,
        'disclaimerAccepted': disclaimerAccepted,
        'paywallShown': paywallShown,
        'entries': entries.map((e) => e.toJson()).toList(),
        'readLessons': readLessons,
        'rewardedExtra': rewardedExtra,
        'rewardedUnlockedLessons': rewardedUnlockedLessons,
        'seenGuides': seenGuides,
        'breathingSessions': breathingSessions,
        'breathingSeconds': breathingSeconds,
        'panicFreeDays': panicFreeDays,
        'lastCheckIn': lastCheckIn,
        'vibration': vibration,
      };

  static ToolkitState fromJson(Map<String, dynamic> j) {
    final extra = (j['rewardedExtra'] as num?)?.toInt() ?? 0;
    final savedUnlocked = ((j['rewardedUnlockedLessons'] as List?) ?? const [])
        .map((e) => (e as num).toInt())
        .toList();
    // Old builds stored only a global counter; keep those lessons open.
    final unlocked =
        savedUnlocked.isNotEmpty ? savedUnlocked : legacyRewardedLessons(extra);
    return ToolkitState(
        themeCode: j['themeCode'] as String? ?? 'system',
        localeCode: j['localeCode'] as String? ?? 'system',
        onboarded: j['onboarded'] as bool? ?? false,
        disclaimerAccepted: j['disclaimerAccepted'] as bool? ?? false,
        paywallShown: j['paywallShown'] as bool? ?? false,
        entries: ((j['entries'] as List?) ?? const [])
            .map((e) => Entry.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        readLessons: ((j['readLessons'] as List?) ?? const [])
            .map((e) => (e as num).toInt())
            .toList(),
        rewardedExtra: extra,
        rewardedUnlockedLessons: unlocked,
        seenGuides: ((j['seenGuides'] as List?) ?? const [])
            .map((e) => '$e')
            .toList(),
        breathingSessions: (j['breathingSessions'] as num?)?.toInt() ?? 0,
        breathingSeconds: (j['breathingSeconds'] as num?)?.toInt() ?? 0,
        panicFreeDays: (j['panicFreeDays'] as num?)?.toInt() ?? 0,
        lastCheckIn: j['lastCheckIn'] as String? ?? '',
        vibration: j['vibration'] as bool? ?? true,
      );
  }
}

class ToolkitNotifier extends Notifier<ToolkitState> {
  static const _key = 'anxietytoolkit_state_v1';

  @override
  ToolkitState build() {
    final prefs = ref.watch(prefsProvider);
    final raw = prefs.getString(_key);
    if (raw == null) return const ToolkitState();
    try {
      return ToolkitState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const ToolkitState();
    }
  }

  Future<void> _save() async {
    await ref.read(prefsProvider).setString(_key, jsonEncode(state.toJson()));
  }

  Future<void> setTheme(String code) async {
    state = state.copyWith(themeCode: code);
    await _save();
  }

  Future<void> setLocale(String code) async {
    state = state.copyWith(localeCode: code);
    await _save();
  }

  Future<void> setVibration(bool on) async {
    state = state.copyWith(vibration: on);
    await _save();
  }

  Future<void> setOnboarded() async {
    state = state.copyWith(onboarded: true);
    await _save();
  }

  Future<void> acceptDisclaimer() async {
    state = state.copyWith(disclaimerAccepted: true);
    await _save();
  }

  Future<void> markPaywallShown() async {
    state = state.copyWith(paywallShown: true);
    await _save();
  }

  Future<void> addEntry(String exerciseId, List<String> values) async {
    final list = List<Entry>.from(state.entries)
      ..add(Entry(
        id: '${DateTime.now().microsecondsSinceEpoch}',
        exerciseId: exerciseId,
        date: dayKey(DateTime.now()),
        values: values,
      ));
    state = state.copyWith(entries: list);
    await _save();
  }

  Future<void> removeEntry(Entry entry) async {
    final list = state.entries
        .where((e) => e.stableId != entry.stableId)
        .toList();
    state = state.copyWith(entries: list);
    await _save();
  }

  /// Edit one entry in place: same id, same date, new answers.
  Future<void> updateEntry(Entry entry, List<String> values) async {
    final list = [
      for (final e in state.entries)
        if (e.stableId == entry.stableId)
          Entry(
            id: e.stableId,
            exerciseId: e.exerciseId,
            date: e.date,
            values: values,
          )
        else
          e,
    ];
    state = state.copyWith(entries: list);
    await _save();
  }

  Future<void> markGuideSeen(String id) async {
    if (state.seenGuides.contains(id)) return;
    state = state.copyWith(seenGuides: [...state.seenGuides, id]);
    await _save();
  }

  Future<void> markLessonRead(int index) async {
    if (state.readLessons.contains(index)) return;
    final list = List<int>.from(state.readLessons)..add(index);
    state = state.copyWith(readLessons: list);
    await _save();
  }

  /// A rewarded ad opens exactly this one lesson.
  Future<void> addRewardedLesson(int lessonIndex) async {
    if (state.rewardedUnlockedLessons.contains(lessonIndex)) return;
    final list = [...state.rewardedUnlockedLessons, lessonIndex];
    state = state.copyWith(
      rewardedUnlockedLessons: list,
      rewardedExtra: list.length,
    );
    await _save();
  }

  Future<void> logBreathing(BreathingPattern pattern) async {
    state = state.copyWith(
      breathingSessions: state.breathingSessions + 1,
      breathingSeconds: state.breathingSeconds + pattern.totalSeconds,
    );
    await _save();
  }

  /// The daily check-in: one tap for a day without panic, one for a day with.
  Future<void> checkIn({required bool panicFree}) async {
    final today = dayKey(DateTime.now());
    if (state.lastCheckIn == today) return;
    state = state.copyWith(
      lastCheckIn: today,
      panicFreeDays: panicFree ? state.panicFreeDays + 1 : state.panicFreeDays,
    );
    await _save();
  }

  Future<void> resetAll() async {
    state = ToolkitState(
      paywallShown: state.paywallShown,
      rewardedExtra: state.rewardedExtra,
      rewardedUnlockedLessons: state.rewardedUnlockedLessons,
      seenGuides: state.seenGuides,
    );
    await _save();
  }
}

final toolkitProvider =
    NotifierProvider<ToolkitNotifier, ToolkitState>(ToolkitNotifier.new);

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
