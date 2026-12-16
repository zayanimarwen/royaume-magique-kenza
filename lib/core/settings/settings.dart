/// Paramètres persistants (audio, séance, parents).
library;

enum SessionLength {
  min5(5),
  min10(10),
  min15(15),
  min20(20),
  min30(30),
  libre(0);

  final int minutes;
  const SessionLength(this.minutes);
  String get label => minutes == 0 ? 'Durée libre (rappels de pause)' : '$minutes minutes';
}

class AudioSettings {
  final bool masterOn;
  final bool voiceOn;
  final bool musicOn;
  final bool sfxOn;
  final bool encouragementsOn;
  final bool autoReadQuestions;
  final double masterVolume;
  final double voiceVolume;
  final double musicVolume;
  final double sfxVolume;
  final double speechRate; // 0.6 .. 1.4
  final String voiceId; // voix embarquée (siwis…) ou 'system'
  final String? systemVoiceName; // voix du système sélectionnée
  final bool microphoneOn;
  final bool allowCloudSpeech; // web : la reconnaissance du navigateur peut passer par un serveur

  const AudioSettings({
    this.masterOn = true,
    this.voiceOn = true,
    this.musicOn = true,
    this.sfxOn = true,
    this.encouragementsOn = true,
    this.autoReadQuestions = true,
    this.masterVolume = 0.9,
    this.voiceVolume = 1.0,
    this.musicVolume = 0.35,
    this.sfxVolume = 0.7,
    this.speechRate = 1.0,
    this.voiceId = 'siwis',
    this.systemVoiceName,
    this.microphoneOn = false,
    this.allowCloudSpeech = false,
  });

  AudioSettings copyWith({
    bool? masterOn,
    bool? voiceOn,
    bool? musicOn,
    bool? sfxOn,
    bool? encouragementsOn,
    bool? autoReadQuestions,
    double? masterVolume,
    double? voiceVolume,
    double? musicVolume,
    double? sfxVolume,
    double? speechRate,
    String? voiceId,
    String? systemVoiceName,
    bool? microphoneOn,
    bool? allowCloudSpeech,
  }) =>
      AudioSettings(
        masterOn: masterOn ?? this.masterOn,
        voiceOn: voiceOn ?? this.voiceOn,
        musicOn: musicOn ?? this.musicOn,
        sfxOn: sfxOn ?? this.sfxOn,
        encouragementsOn: encouragementsOn ?? this.encouragementsOn,
        autoReadQuestions: autoReadQuestions ?? this.autoReadQuestions,
        masterVolume: masterVolume ?? this.masterVolume,
        voiceVolume: voiceVolume ?? this.voiceVolume,
        musicVolume: musicVolume ?? this.musicVolume,
        sfxVolume: sfxVolume ?? this.sfxVolume,
        speechRate: speechRate ?? this.speechRate,
        voiceId: voiceId ?? this.voiceId,
        systemVoiceName: systemVoiceName ?? this.systemVoiceName,
        microphoneOn: microphoneOn ?? this.microphoneOn,
        allowCloudSpeech: allowCloudSpeech ?? this.allowCloudSpeech,
      );

  Map<String, dynamic> toJson() => {
        'master': masterOn,
        'voice': voiceOn,
        'music': musicOn,
        'sfx': sfxOn,
        'enc': encouragementsOn,
        'auto': autoReadQuestions,
        'mv': masterVolume,
        'vv': voiceVolume,
        'muv': musicVolume,
        'sv': sfxVolume,
        'rate': speechRate,
        'vid': voiceId,
        if (systemVoiceName != null) 'svn': systemVoiceName,
        'mic': microphoneOn,
        'cloud': allowCloudSpeech,
      };

  factory AudioSettings.fromJson(Map<String, dynamic> j) {
    const d = AudioSettings();
    double n(String k, double def) => (j[k] as num?)?.toDouble() ?? def;
    return AudioSettings(
      masterOn: (j['master'] ?? d.masterOn) as bool,
      voiceOn: (j['voice'] ?? d.voiceOn) as bool,
      musicOn: (j['music'] ?? d.musicOn) as bool,
      sfxOn: (j['sfx'] ?? d.sfxOn) as bool,
      encouragementsOn: (j['enc'] ?? d.encouragementsOn) as bool,
      autoReadQuestions: (j['auto'] ?? d.autoReadQuestions) as bool,
      masterVolume: n('mv', d.masterVolume),
      voiceVolume: n('vv', d.voiceVolume),
      musicVolume: n('muv', d.musicVolume),
      sfxVolume: n('sv', d.sfxVolume),
      speechRate: n('rate', d.speechRate),
      voiceId: (j['vid'] ?? d.voiceId) as String,
      systemVoiceName: j['svn'] as String?,
      microphoneOn: (j['mic'] ?? d.microphoneOn) as bool,
      allowCloudSpeech: (j['cloud'] ?? d.allowCloudSpeech) as bool,
    );
  }
}

class ParentSettings {
  final String pin; // vide = pas encore configuré
  final SessionLength sessionLength;
  final bool strictCap; // plafond strict : la séance se termine
  final int dailyCapMinutes; // 0 = pas de plafond quotidien
  final int breakReminderMinutes; // rappels en durée libre
  final List<String> readingOrder; // vide = ordre par défaut
  final Set<String> enabledDomains;
  final Set<String> focusSkills;
  final Set<String> disabledSkills;
  final int difficultyOffset;
  final String maxLevel;
  final bool parentReadAloud; // activités de lecture à voix haute validées par un adulte
  final bool reduceMotion;
  final bool coloredSyllables;
  final double textScale;
  final Set<String> disabledActivities;

  const ParentSettings({
    this.pin = '',
    this.sessionLength = SessionLength.min15,
    this.strictCap = false,
    this.dailyCapMinutes = 30,
    this.breakReminderMinutes = 15,
    this.readingOrder = const [],
    this.enabledDomains = const {'lecture', 'phonologie', 'ecriture', 'comprehension', 'maths'},
    this.focusSkills = const {},
    this.disabledSkills = const {},
    this.difficultyOffset = 0,
    this.maxLevel = 'CE1',
    this.parentReadAloud = true,
    this.reduceMotion = false,
    this.coloredSyllables = true,
    this.textScale = 1.0,
    this.disabledActivities = const {},
  });

  ParentSettings copyWith({
    String? pin,
    SessionLength? sessionLength,
    bool? strictCap,
    int? dailyCapMinutes,
    int? breakReminderMinutes,
    List<String>? readingOrder,
    Set<String>? enabledDomains,
    Set<String>? focusSkills,
    Set<String>? disabledSkills,
    int? difficultyOffset,
    String? maxLevel,
    bool? parentReadAloud,
    bool? reduceMotion,
    bool? coloredSyllables,
    double? textScale,
    Set<String>? disabledActivities,
  }) =>
      ParentSettings(
        pin: pin ?? this.pin,
        sessionLength: sessionLength ?? this.sessionLength,
        strictCap: strictCap ?? this.strictCap,
        dailyCapMinutes: dailyCapMinutes ?? this.dailyCapMinutes,
        breakReminderMinutes: breakReminderMinutes ?? this.breakReminderMinutes,
        readingOrder: readingOrder ?? this.readingOrder,
        enabledDomains: enabledDomains ?? this.enabledDomains,
        focusSkills: focusSkills ?? this.focusSkills,
        disabledSkills: disabledSkills ?? this.disabledSkills,
        difficultyOffset: difficultyOffset ?? this.difficultyOffset,
        maxLevel: maxLevel ?? this.maxLevel,
        parentReadAloud: parentReadAloud ?? this.parentReadAloud,
        reduceMotion: reduceMotion ?? this.reduceMotion,
        coloredSyllables: coloredSyllables ?? this.coloredSyllables,
        textScale: textScale ?? this.textScale,
        disabledActivities: disabledActivities ?? this.disabledActivities,
      );

  Map<String, dynamic> toJson() => {
        'pin': pin,
        'len': sessionLength.name,
        'strict': strictCap,
        'cap': dailyCapMinutes,
        'brk': breakReminderMinutes,
        'order': readingOrder,
        'domains': enabledDomains.toList(),
        'focus': focusSkills.toList(),
        'off': disabledSkills.toList(),
        'diff': difficultyOffset,
        'max': maxLevel,
        'ra': parentReadAloud,
        'rm': reduceMotion,
        'cs': coloredSyllables,
        'ts': textScale,
        'offAct': disabledActivities.toList(),
      };

  factory ParentSettings.fromJson(Map<String, dynamic> j) {
    const d = ParentSettings();
    Set<String> set(String k, Set<String> def) => j[k] == null ? def : Set<String>.from(j[k] as List);
    return ParentSettings(
      pin: (j['pin'] ?? '') as String,
      sessionLength: SessionLength.values.asNameMap()[j['len']] ?? d.sessionLength,
      strictCap: (j['strict'] ?? d.strictCap) as bool,
      dailyCapMinutes: (j['cap'] ?? d.dailyCapMinutes) as int,
      breakReminderMinutes: (j['brk'] ?? d.breakReminderMinutes) as int,
      readingOrder: List<String>.from(j['order'] as List? ?? const []),
      enabledDomains: set('domains', d.enabledDomains),
      focusSkills: set('focus', d.focusSkills),
      disabledSkills: set('off', d.disabledSkills),
      difficultyOffset: (j['diff'] ?? 0) as int,
      maxLevel: (j['max'] ?? d.maxLevel) as String,
      parentReadAloud: (j['ra'] ?? d.parentReadAloud) as bool,
      reduceMotion: (j['rm'] ?? d.reduceMotion) as bool,
      coloredSyllables: (j['cs'] ?? d.coloredSyllables) as bool,
      textScale: (j['ts'] as num?)?.toDouble() ?? 1.0,
      disabledActivities: set('offAct', const {}),
    );
  }
}
