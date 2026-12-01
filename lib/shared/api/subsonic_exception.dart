/// Every failure of a Subsonic request. The message is safe to show: it never
/// contains a request URL, which would carry the auth token.
class SubsonicException implements Exception {
  SubsonicException(this.message, {this.code});

  final String message;

  /// The Subsonic error code: set when the server was reached but rejected
  /// the request (e.g. a wrong password).
  final int? code;

  @override
  String toString() => message;
}
