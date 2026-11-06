/// API keys used by optional cloud features.
///
/// For production, do not ship keys in the client. Route these calls through
/// the backend (see backend/image_to_3d.py) and keep the key server-side.
class ApiKeys {
  /// Meshy (https://www.meshy.ai) API key for image-to-3D. Get one at
  /// https://www.meshy.ai/settings/api (free tier available).
  static const String meshy = 'REPLACE_WITH_YOUR_MESHY_API_KEY';
}