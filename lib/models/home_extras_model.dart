/// A sport tab (Soccer, Football, Rugby, Cricket, Basketball...).
class SportCategory {
  const SportCategory({required this.id, required this.name});

  final String id;
  final String name;

  factory SportCategory.fromJson(Map<String, dynamic> json) {
    final name = '${json['name'] ?? json['title'] ?? ''}'.trim();
    final id = '${json['slug'] ?? json['id'] ?? name}'.trim();
    if (name.isEmpty) {
      throw const FormatException('Category is missing a name.');
    }
    return SportCategory(id: id, name: name);
  }
}

/// An advert shown in the home swiper.
class AdBanner {
  const AdBanner({required this.imageUrl, required this.targetUrl});

  final String imageUrl;
  final String targetUrl;

  factory AdBanner.fromJson(Map<String, dynamic> json) => AdBanner(
    imageUrl: '${json['image_url'] ?? json['imageUrl'] ?? json['image'] ?? ''}',
    targetUrl:
        '${json['target_url'] ?? json['targetUrl'] ?? json['url'] ?? json['link'] ?? ''}',
  );
}
