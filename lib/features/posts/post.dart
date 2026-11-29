enum PostKind {
  text('Text post', 'Share a thought, question or update.'),
  experience('Personal experience', 'Share what you did and what you learned.'),
  recap('Event recap', 'Tell the story of an event you attended.');

  const PostKind(this.label, this.description);
  final String label;
  final String description;
}

/// The host app supplies its signed-in user. This module contains no login.
class PostAuthor {
  const PostAuthor({required this.id, required this.name});
  final String id;
  final String name;
  Map<String, dynamic> toJson() => {'id': id, 'name': name};
  factory PostAuthor.fromJson(Map<String, dynamic> json) =>
      PostAuthor(id: json['id'] as String, name: json['name'] as String);
}

class PostComment {
  const PostComment({
    required this.author,
    required this.text,
    required this.createdAt,
  });
  final PostAuthor author;
  final String text;
  final DateTime createdAt;
  Map<String, dynamic> toJson() => {
    'author': author.toJson(),
    'text': text,
    'createdAt': createdAt.toIso8601String(),
  };
  factory PostComment.fromJson(Map<String, dynamic> json) => PostComment(
    author: PostAuthor.fromJson(
      Map<String, dynamic>.from(json['author'] as Map),
    ),
    text: json['text'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}

class Post {
  Post({
    required this.id,
    required this.author,
    required this.kind,
    required this.body,
    required this.createdAt,
    this.title = '',
    this.location = '',
    this.eventDate,
    List<String> photos = const [],
    Set<String> likedBy = const {},
    List<PostComment> comments = const [],
  }) : photos = List.unmodifiable(photos),
       likedBy = Set.unmodifiable(likedBy),
       comments = List.unmodifiable(comments);
  final String id;
  final PostAuthor author;
  final PostKind kind;
  final String title, body, location;
  final DateTime createdAt;
  final DateTime? eventDate;
  final List<String> photos;
  final Set<String> likedBy;
  final List<PostComment> comments;

  Post withInteractions({Set<String>? likedBy, List<PostComment>? comments}) =>
      Post(
        id: id,
        author: author,
        kind: kind,
        body: body,
        createdAt: createdAt,
        title: title,
        location: location,
        eventDate: eventDate,
        photos: photos,
        likedBy: likedBy ?? this.likedBy,
        comments: comments ?? this.comments,
      );
  Map<String, dynamic> toJson() => {
    'id': id,
    'author': author.toJson(),
    'kind': kind.name,
    'title': title,
    'body': body,
    'createdAt': createdAt.toIso8601String(),
    'location': location,
    'eventDate': eventDate?.toIso8601String(),
    'photos': photos,
    'likedBy': likedBy.toList(),
    'comments': comments.map((c) => c.toJson()).toList(),
  };
  factory Post.fromJson(Map<String, dynamic> json) => Post(
    id: json['id'] as String,
    author: PostAuthor.fromJson(
      Map<String, dynamic>.from(json['author'] as Map),
    ),
    kind: PostKind.values.byName(json['kind'] as String),
    title: json['title'] as String? ?? '',
    body: json['body'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    location: json['location'] as String? ?? '',
    eventDate: json['eventDate'] == null
        ? null
        : DateTime.parse(json['eventDate'] as String),
    photos: List<String>.from(json['photos'] as List? ?? []),
    likedBy: Set<String>.from(
      json['likedBy'] is List ? json['likedBy'] as List : const [],
    ),
    comments: (json['comments'] as List? ?? [])
        .map((c) => PostComment.fromJson(Map<String, dynamic>.from(c as Map)))
        .toList(),
  );
}

String postDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

String postShareText(Post post) => [
  '${post.kind.label} · LifeLoop',
  'By ${post.author.name}',
  if (post.title.isNotEmpty) post.title,
  post.body,
  if (post.eventDate != null) 'Event date: ${postDate(post.eventDate!)}',
  if (post.location.isNotEmpty) 'Location: ${post.location}',
].join('\n\n');
