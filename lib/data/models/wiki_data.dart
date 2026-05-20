/// Data dari Wikipedia API yang di-cache.
class WikiData {
  final String title;
  final String? description;
  final String? imageUrl;

  const WikiData({
    required this.title,
    this.description,
    this.imageUrl,
  });

  bool get hasImage => imageUrl != null && imageUrl!.isNotEmpty;
  bool get hasDescription => description != null && description!.isNotEmpty;

  @override
  String toString() => 'WikiData(title: $title, hasImage: $hasImage)';
}
