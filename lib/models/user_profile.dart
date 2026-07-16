class UserProfile {
  final String pubkey;
  final String name;
  final String about;
  final String picture;
  final String banner;
  final String gender;

  UserProfile({
    required this.pubkey,
    required this.name,
    this.about = '',
    this.picture = '',
    this.banner = '',
    this.gender = '',
  });

  UserProfile copyWith({
    String? pubkey,
    String? name,
    String? about,
    String? picture,
    String? banner,
    String? gender,
  }) {
    return UserProfile(
      pubkey: pubkey ?? this.pubkey,
      name: name ?? this.name,
      about: about ?? this.about,
      picture: picture ?? this.picture,
      banner: banner ?? this.banner,
      gender: gender ?? this.gender,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'about': about,
      'picture': picture,
      'banner': banner,
      'gender': gender,
    };
  }
}
