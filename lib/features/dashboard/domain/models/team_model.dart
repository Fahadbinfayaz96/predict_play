
class TeamModel  {
  final String id;
  final String name;
  final String? logoUrl;
  final String? tagline;
  final int followersCount;
  final double trendingScore;
    final Map<String, dynamic> stats; 

  const TeamModel({
    required this.id,
    required this.name,
    this.logoUrl,
    this.tagline,
    this.followersCount = 0,
    this.trendingScore = 0.0,
     this.stats = const {},
  });

  factory TeamModel.fromMap(Map<String, dynamic> data, String id) {
    return TeamModel(
      id: id,
      name: data['name'] ?? '',
      logoUrl: data['logoUrl'],
      tagline: data['tagline'],
      followersCount: (data['followersCount'] ?? 0) as int,
      trendingScore: ((data['trendingScore'] ?? 0) as num).toDouble(),
       stats: Map<String, dynamic>.from(data['stats'] ?? {})
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'logoUrl': logoUrl,
        'tagline': tagline,
        'followers': followersCount,
        'trendingScore': trendingScore,
         'stats': stats,
      };


}
