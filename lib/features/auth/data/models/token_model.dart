/// Model representing a JWT access/refresh token pair.
///
/// Returned by the `/api/auth/refresh` endpoint after successful token rotation.
class TokenPair {
  final String accessToken;
  final String refreshToken;

  const TokenPair({
    required this.accessToken,
    required this.refreshToken,
  });

  factory TokenPair.fromJson(Map<String, dynamic> json) {
    return TokenPair(
      accessToken: json['access_token'] as String? ?? '',
      refreshToken: json['refresh_token'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'refresh_token': refreshToken,
    };
  }

  @override
  String toString() =>
      'TokenPair(hasAccess: ${accessToken.isNotEmpty}, hasRefresh: ${refreshToken.isNotEmpty})';
}
