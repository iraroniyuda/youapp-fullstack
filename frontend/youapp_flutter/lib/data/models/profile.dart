class Profile {
  final String? id;  
  final String? username;
  final String? displayName;
  final String? gender;
  final DateTime? birthday;
  final String? horoscope;
  final String? zodiac;
  final int? heightCm;
  final int? weightKg;
  final List<String> interests;
  final String? avatarUrl;

  Profile({
    this.id, 
    this.username,
    this.displayName,
    this.gender,
    this.birthday,
    this.horoscope,
    this.zodiac,
    this.heightCm,
    this.weightKg,
    List<String>? interests,
    this.avatarUrl,
  }) : interests = interests ?? const [];


  factory Profile.empty() => Profile(interests: const []);


  Profile copyWith({
    String? id,
    String? username,
    String? displayName,
    String? gender,
    DateTime? birthday,
    String? horoscope,
    String? zodiac,
    int? heightCm,
    int? weightKg,
    List<String>? interests,
    String? avatarUrl,
  }) {
    return Profile(
      id: id ?? this.id,     
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      gender: gender ?? this.gender,
      birthday: birthday ?? this.birthday,
      horoscope: horoscope ?? this.horoscope,
      zodiac: zodiac ?? this.zodiac,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      interests: interests ?? this.interests,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }

  static Map<String, dynamic> _asMap(dynamic v) =>
      (v is Map<String, dynamic>) ? v : <String, dynamic>{};

  static Map<String, dynamic> _unwrapRoot(Map<String, dynamic> json) {
    final data = _asMap(json['data']);
    if (data.isNotEmpty) {
      final profInData = _asMap(data['profile']);
      if (profInData.isNotEmpty) return profInData;
      return data;
    }
    final profile = _asMap(json['profile']);
    if (profile.isNotEmpty) return profile;
    return json;
  }

  static DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    if (v is int) {
      final isMs = v.abs() >= 1000000000000;
      return DateTime.fromMillisecondsSinceEpoch(isMs ? v : v * 1000, isUtc: false);
    }
    final s = v.toString().trim();
    if (s.isEmpty) return null;
    try {
      return DateTime.parse(s);
    } catch (_) {
      return null;
    }
  }

  static int? _parseInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is double) return v.round();
    return int.tryParse(v.toString());
  }

  static List<String> _parseStringList(dynamic v) {
    if (v is List) {
      return v.map((e) => e?.toString() ?? '')
          .where((s) => s.trim().isNotEmpty)
          .toList(growable: false);
    }
    return const [];
  }

  static String? _pickUsername(Map<String, dynamic> m) {
    return (m['username'] ??
            m['userName'] ??
            m['user_name'] ??
            m['name']
            ) as String?;
  }

  static String? _pickAvatar(Map<String, dynamic> m) {
    return (m['avatar'] ??
            m['avatarUrl'] ??
            m['avatar_url'] ??
            m['photo'] ??
            m['image'])?.toString();
  }


  factory Profile.fromJson(Map<String, dynamic> json) {
    final root = _unwrapRoot(json);

    final userObj = _asMap(root['user']);
    final uname = _pickUsername(root) ?? _pickUsername(userObj);

    return Profile(
      id: (root['id'] ?? root['_id'] ?? userObj['id'] ?? userObj['_id'])?.toString(),
      username: uname?.trim(),
      displayName: (root['displayName'] ?? root['fullName'] ?? root['name'])?.toString(),
      gender: root['gender']?.toString(),
      birthday: _parseDate(root['birthday']),
      horoscope: root['horoscope']?.toString(),
      zodiac: root['zodiac']?.toString(),
      heightCm: _parseInt(root['height'] ?? root['heightCm'] ?? root['height_cm']),
      weightKg: _parseInt(root['weight'] ?? root['weightKg'] ?? root['weight_kg']),
      interests: _parseStringList(root['interests']),
      avatarUrl: _pickAvatar(root),
    );
  }

  Map<String, dynamic> toJson() {
    String? _dateYYYYMMDD(DateTime? d) {
      if (d == null) return null;
      final y = d.year.toString().padLeft(4, '0');
      final m = d.month.toString().padLeft(2, '0');
      final day = d.day.toString().padLeft(2, '0');
      return '$y-$m-$day';
    }

    return <String, dynamic>{
      if (username != null) 'username': username,
      if (displayName != null) 'displayName': displayName,
      if (gender != null) 'gender': gender,
      if (birthday != null) 'birthday': _dateYYYYMMDD(birthday),
      if (horoscope != null) 'horoscope': horoscope,
      if (zodiac != null) 'zodiac': zodiac,
      if (heightCm != null) 'height': heightCm,
      if (weightKg != null) 'weight': weightKg,
      'interests': interests,
      if (avatarUrl != null) 'avatar': avatarUrl,
    };
  }

  @override
  String toString() {
    return 'Profile(username: $username, displayName: $displayName, gender: $gender, '
        'birthday: $birthday, horoscope: $horoscope, zodiac: $zodiac, '
        'heightCm: $heightCm, weightKg: $weightKg, interests: $interests, avatarUrl: $avatarUrl)';
  }
}
