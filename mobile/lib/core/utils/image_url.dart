import 'package:elearning_social_mobile/core/constants/api_constants.dart';

// Builds a full, loadable URL from whatever the backend returns.
// Handles: null/empty, already-full URLs, and relative paths like "/uploads/avatars/x.jpg".
String? resolveImageUrl(String? path) {
  if (path == null || path.isEmpty) return null;
  if (path.startsWith('http')) return path;
  if (path.startsWith('/')) return '${ApiConstants.baseUrl}$path';
  return path;
}