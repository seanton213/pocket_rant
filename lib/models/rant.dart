import 'dart:convert';

enum Mood {
  fuming('😤', 'Fuming'),
  frustrated('😠', 'Frustrated'),
  annoyed('😒', 'Annoyed'),
  overwhelmed('😩', 'Overwhelmed'),
  sad('😔', 'Sad'),
  meh('😐', 'Meh');

  const Mood(this.emoji, this.label);
  final String emoji;
  final String label;
}

class Rant {
  const Rant({
    required this.id,
    required this.content,
    required this.moodBefore,
    required this.createdAt,
    this.moodAfter,
  });

  final String id;
  final String content;
  final Mood moodBefore;
  final Mood? moodAfter;
  final DateTime createdAt;

  int get wordCount => content.trim().isEmpty
      ? 0
      : content.trim().split(RegExp(r'\s+')).length;

  bool get feltBetter {
    if (moodAfter == null) return false;
    return moodAfter!.index > moodBefore.index;
  }

  Rant copyWith({
    String? content,
    Mood? moodBefore,
    Mood? moodAfter,
  }) {
    return Rant(
      id: id,
      content: content ?? this.content,
      moodBefore: moodBefore ?? this.moodBefore,
      moodAfter: moodAfter ?? this.moodAfter,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'content': content,
        'moodBefore': moodBefore.name,
        'moodAfter': moodAfter?.name,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Rant.fromJson(Map<String, dynamic> json) => Rant(
        id: json['id'] as String,
        content: json['content'] as String,
        moodBefore: Mood.values.byName(json['moodBefore'] as String),
        moodAfter: json['moodAfter'] != null
            ? Mood.values.byName(json['moodAfter'] as String)
            : null,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  static List<Rant> listFromJson(String source) {
    final list = jsonDecode(source) as List<dynamic>;
    return list
        .map((e) => Rant.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static String listToJson(List<Rant> rants) {
    return jsonEncode(rants.map((r) => r.toJson()).toList());
  }
}
