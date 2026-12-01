/// A decoded JSON object.
typedef Json = Map<String, dynamic>;

/// [value] as a list of objects. Subsonic returns a single object instead of
/// a one-element list when there is only one result, and omits empty lists.
List<Json> jsonList(Object? value) {
  if (value is List) return value.cast<Json>();
  if (value is Map) return [value.cast<String, dynamic>()];
  return const [];
}

int jsonInt(Object? v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;

int? jsonIntOrNull(Object? v) => v == null ? null : jsonInt(v);

String? jsonString(Object? v) => v?.toString();

DateTime? jsonDate(Object? v) => v == null ? null : DateTime.tryParse('$v');

Duration jsonSeconds(Object? v) => Duration(seconds: jsonInt(v));
