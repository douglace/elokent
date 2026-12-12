enum Skill { diction, voice, rhythm, rhetoric, improvisation, presence }

enum Level { beginner, intermediate, advanced, expert }

enum SessionKind { lesson, exercise, studio }

enum SessionStatus { inProgress, completed, cancelled }

enum PracticeGoal { general, confidence, diction, speech }

enum AppTheme { system, light, dark }

class Preferences {
  const Preferences({
    this.initialLevel = Level.beginner,
    this.dailyMinutes = 5,
    this.goal = PracticeGoal.general,
    this.wpm = 135,
    this.fontSize = 28,
    this.theme = AppTheme.system,
    this.showMarks = true,
    this.reminders = false,
    this.themes = const [],
    this.originalVersion = false,
    this.dictionVoice = false,
    this.countdown = false,
    this.mirrorMode = false,
    this.useSerif = false,
    this.narrowMargins = false,
    this.hapticCues = true,
    this.aidLevel,
  });

  static const dailyOptions = [5, 10, 15];

  /// Tailles de texte proposées pour le prompteur.
  static const fontSizes = [24.0, 28.0, 34.0];

  Preferences copyWith({
    Level? initialLevel,
    double? fontSize,
    AppTheme? theme,
    bool? showMarks,
    List<String>? themes,
    bool? originalVersion,
    bool? dictionVoice,
    bool? countdown,
    bool? mirrorMode,
    bool? useSerif,
    bool? narrowMargins,
    bool? hapticCues,
    String? aidLevel,
  }) => Preferences(
    initialLevel: initialLevel ?? this.initialLevel,
    dailyMinutes: dailyMinutes,
    goal: goal,
    wpm: wpm,
    fontSize: fontSize ?? this.fontSize,
    theme: theme ?? this.theme,
    showMarks: showMarks ?? this.showMarks,
    reminders: reminders,
    themes: themes ?? this.themes,
    originalVersion: originalVersion ?? this.originalVersion,
    dictionVoice: dictionVoice ?? this.dictionVoice,
    countdown: countdown ?? this.countdown,
    mirrorMode: mirrorMode ?? this.mirrorMode,
    useSerif: useSerif ?? this.useSerif,
    narrowMargins: narrowMargins ?? this.narrowMargins,
    hapticCues: hapticCues ?? this.hapticCues,
    aidLevel: aidLevel ??
        (showMarks != null && showMarks != this.showMarks
            ? (showMarks ? 'guided' : 'stage')
            : this.aidLevel),
  );

  final Level initialLevel;
  final int dailyMinutes;
  final PracticeGoal goal;
  final int wpm;
  final double fontSize;
  final AppTheme theme;
  final bool showMarks;
  final bool reminders;

  /// Thèmes préférés : leurs discours sont proposés en premier.
  final List<String> themes;

  /// Vrai si les discours en anglais (VO) sont affichés d'emblée.
  final bool originalVersion;
  final bool dictionVoice;

  /// Options de confort du téléprompteur.
  final bool countdown;
  final bool mirrorMode;
  final bool useSerif;
  final bool narrowMargins;
  final bool hapticCues;

  /// Niveau d'aide pédagogique du prompteur (`guided`, `minimal`, `stage`).
  final String? aidLevel;

  String get effectiveAidLevel => aidLevel ?? (showMarks ? 'guided' : 'stage');

  factory Preferences.fromJson(Map<String, dynamic> json) => Preferences(
    initialLevel: Level.values.byName(json['initialLevel'] as String),
    dailyMinutes: json['dailyMinutes'] as int,
    goal: PracticeGoal.values.byName(json['goal'] as String),
    wpm: json['wpm'] as int,
    fontSize: (json['fontSize'] as num).toDouble(),
    theme: AppTheme.values.byName(json['theme'] as String),
    showMarks: json['showMarks'] as bool,
    reminders: json['reminders'] as bool,
    // Absents des préférences enregistrées avant le lot 3.
    themes: ((json['themes'] as List?) ?? const []).cast<String>(),
    originalVersion: (json['originalVersion'] as bool?) ?? false,
    dictionVoice: (json['dictionVoice'] as bool?) ?? false,
    countdown: (json['countdown'] as bool?) ?? false,
    mirrorMode: (json['mirrorMode'] as bool?) ?? false,
    useSerif: (json['useSerif'] as bool?) ?? false,
    narrowMargins: (json['narrowMargins'] as bool?) ?? false,
    hapticCues: (json['hapticCues'] as bool?) ?? true,
    aidLevel: json['aidLevel'] as String?,
  );

  Map<String, Object?> toJson() => {
    'initialLevel': initialLevel.name,
    'dailyMinutes': dailyMinutes,
    'goal': goal.name,
    'wpm': wpm,
    'fontSize': fontSize,
    'theme': theme.name,
    'showMarks': showMarks,
    'reminders': reminders,
    'themes': themes,
    'originalVersion': originalVersion,
    'dictionVoice': dictionVoice,
    'countdown': countdown,
    'mirrorMode': mirrorMode,
    'useSerif': useSerif,
    'narrowMargins': narrowMargins,
    'hapticCues': hapticCues,
    if (aidLevel != null) 'aidLevel': aidLevel,
  };
}

class PracticeSession {
  const PracticeSession({
    required this.id,
    required this.kind,
    required this.sourceId,
    required this.startedAt,
    this.status = SessionStatus.inProgress,
    this.completedAt,
    this.localDate,
    this.activeSeconds = 0,
    this.skills = const [],
    this.stepIndex = 0,
    this.optionalRating,
    this.notes,
  });

  final String id;
  final SessionKind kind;
  final String sourceId;
  final SessionStatus status;
  final DateTime startedAt;
  final DateTime? completedAt;
  final String? localDate;
  final int activeSeconds;
  final List<Skill> skills;
  final int stepIndex;
  final int? optionalRating;
  final String? notes;

  factory PracticeSession.fromJson(Map<String, dynamic> json) {
    final completedAt = json['completedAt'] as String?;
    return PracticeSession(
      id: json['id'] as String,
      kind: SessionKind.values.byName(json['kind'] as String),
      sourceId: json['sourceId'] as String,
      status: SessionStatus.values.byName(json['status'] as String),
      startedAt: DateTime.parse(json['startedAt'] as String),
      completedAt: completedAt == null ? null : DateTime.parse(completedAt),
      localDate: json['localDate'] as String?,
      activeSeconds: json['activeSeconds'] as int,
      skills: (json['skills'] as List)
          .cast<String>()
          .map(Skill.values.byName)
          .toList(),
      stepIndex: json['stepIndex'] as int,
      optionalRating: json['optionalRating'] as int?,
      notes: json['notes'] as String?,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'kind': kind.name,
    'sourceId': sourceId,
    'status': status.name,
    'startedAt': startedAt.toUtc().toIso8601String(),
    'completedAt': completedAt?.toUtc().toIso8601String(),
    'localDate': localDate,
    'activeSeconds': activeSeconds,
    'skills': skills.map((skill) => skill.name).toList(),
    'stepIndex': stepIndex,
    'optionalRating': optionalRating,
    'notes': notes,
  };
}

class UserSpeech {
  const UserSpeech({
    required this.id,
    required this.title,
    required this.content,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String content;
  final DateTime updatedAt;

  factory UserSpeech.fromJson(Map<String, dynamic> json) => UserSpeech(
    id: json['id'] as String,
    title: json['title'] as String,
    content: json['content'] as String,
    updatedAt: DateTime.parse(json['updatedAt'] as String),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };
}
