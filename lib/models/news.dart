class News {
  final int id;
  final int userId;
  final String judul;
  final String isi;
  final String? gambar;
  final String createdAt;
  final String updatedAt;
  final Map<String, dynamic>? user;
  final List<Comment> komentar;

  News({
    required this.id,
    required this.userId,
    required this.judul,
    required this.isi,
    this.gambar,
    required this.createdAt,
    required this.updatedAt,
    this.user,
    required this.komentar,
  });

  factory News.fromJson(Map<String, dynamic> json) {
    var comments = <Comment>[];
    if (json['komentar'] != null) {
      var komList = json['komentar'];
      if (komList is List) {
        comments = komList
            .map((c) => Comment.fromJson(c as Map<String, dynamic>))
            .toList();
      }
    }
    return News(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      judul: json['judul'] ?? json['title'] ?? '',
      isi: json['isi'] ?? json['content'] ?? '',
      gambar: json['gambar'],
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      user: json['user'] is Map ? json['user'] as Map<String, dynamic> : null,
      komentar: comments,
    );
  }
}

class Comment {
  final int id;
  final int userId;
  final String isi;
  final String? userName;
  final String createdAt;

  Comment({
    required this.id,
    required this.userId,
    required this.isi,
    this.userName,
    required this.createdAt,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      isi: json['isi'] ?? json['content'] ?? '',
      userName: json['user'] != null ? json['user']['name'] : null,
      createdAt: json['created_at'] ?? '',
    );
  }
}
