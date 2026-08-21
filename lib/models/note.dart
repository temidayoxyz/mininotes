/// A single note. Plain text in, plain text out.
class Note {
  String id;
  String title;
  String body;
  bool pinned;
  final int createdAt;
  int updatedAt;

  Note({
    required this.id,
    required this.title,
    required this.body,
    this.pinned = false,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'pinned': pinned,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  factory Note.fromJson(Map<String, dynamic> j) => Note(
        id: j['id'] as String,
        title: (j['title'] ?? '') as String,
        body: (j['body'] ?? '') as String,
        pinned: (j['pinned'] ?? false) as bool,
        createdAt: (j['createdAt'] ?? 0) as int,
        updatedAt: (j['updatedAt'] ?? 0) as int,
      );

  /// Decorative pseudo-filename shown in prompts, e.g. `meeting_notes.md`.
  String get fileName {
    var slug = title
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    if (slug.length > 24) slug = slug.substring(0, 24);
    if (slug.isEmpty) slug = 'untitled';
    return '$slug.md';
  }

  String get preview =>
      body.trim().replaceAll(RegExp(r'\s+'), ' ');

  int get lineCount => body.isEmpty ? 0 : body.split('\n').length;
  int get charCount => body.length;
  int get wordCount {
    final t = body.trim();
    return t.isEmpty ? 0 : t.split(RegExp(r'\s+')).length;
  }

  static String fmtDate(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    String p(int v) => v.toString().padLeft(2, '0');
    return '${d.year}-${p(d.month)}-${p(d.day)} ${p(d.hour)}:${p(d.minute)}';
  }

  static String fmtTime(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    String p(int v) => v.toString().padLeft(2, '0');
    return '${p(d.hour)}:${p(d.minute)}:${p(d.second)}';
  }
}
