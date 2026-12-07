import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../../../core/api/api_client.dart';
import '../../../core/models/localized_text.dart';
import '../../../core/models/plant_care.dart';
import 'store_controller.dart';

/// Calls to /products on the backend. All of them throw [ApiException].
abstract final class ProductsApi {
  /// Approved products; with [all] an admin gets every product and a
  /// company also gets its own products that wait for approval.
  static Future<List<StoreProduct>> list(
      {String? token, bool all = false}) async {
    final http.Response res;
    try {
      res = await http.get(
        Uri.parse('$kApiBase/products${all ? '?all=1' : ''}'),
        headers: {if (token != null) 'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 20));
    } catch (_) {
      throw const ApiException('network', 'Could not reach the server.');
    }
    if (res.statusCode != 200) {
      throw ApiException('http_${res.statusCode}', null, res.statusCode);
    }
    final rows = jsonDecode(utf8.decode(res.bodyBytes)) as List;
    return [for (final r in rows) fromJson(r as Map<String, dynamic>)];
  }

  static Future<StoreProduct> create(
    String token,
    Map<String, dynamic> fields,
  ) async =>
      fromJson(await apiPost('/products', fields, token: token));

  static Future<StoreProduct> update(
    String token,
    String id,
    Map<String, dynamic> fields,
  ) async =>
      fromJson(await _send('PATCH', '/products/$id', token, fields));

  static Future<void> delete(String token, String id) =>
      _send('DELETE', '/products/$id', token);

  /// Uploads a product photo; returns its path on the server
  /// ('/uploads/...'), which [spImage] can show.
  static Future<String> uploadPhoto(String token, Uint8List bytes) async {
    final req = http.MultipartRequest(
      'POST',
      Uri.parse('$kApiBase/products/uploads'),
    )
      ..headers['Authorization'] = 'Bearer $token'
      ..files.add(http.MultipartFile.fromBytes(
        'image',
        bytes,
        filename: 'photo.jpg',
        contentType: MediaType('image', _imageType(bytes)),
      ));
    final http.StreamedResponse res;
    try {
      res = await req.send().timeout(const Duration(seconds: 30));
    } catch (_) {
      throw const ApiException('network', 'Could not reach the server.');
    }
    final body = jsonDecode(await res.stream.bytesToString()) as Map;
    if (res.statusCode != 201) {
      throw ApiException(body['code']?.toString() ?? 'upload_failed');
    }
    return body['path'] as String;
  }

  /// png / webp / jpeg, from the file's first bytes.
  static String _imageType(Uint8List b) {
    if (b.length > 3 && b[0] == 0x89 && b[1] == 0x50) return 'png';
    if (b.length > 11 && b[8] == 0x57 && b[9] == 0x45) return 'webp';
    return 'jpeg';
  }

  static Future<Map<String, dynamic>> _send(
    String method,
    String path,
    String token, [
    Map<String, dynamic>? body,
  ]) async {
    final http.Response res;
    try {
      final req = http.Request(method, Uri.parse('$kApiBase$path'))
        ..headers.addAll({
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        });
      if (body != null) req.body = jsonEncode(body);
      res = await http.Response.fromStream(
        await req.send().timeout(const Duration(seconds: 20)),
      );
    } catch (_) {
      throw const ApiException('network', 'Could not reach the server.');
    }
    final decoded = res.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    if (res.statusCode >= 200 && res.statusCode < 300) return decoded;
    throw ApiException(
      decoded['code']?.toString() ?? 'http_${res.statusCode}',
      decoded['detail']?.toString(),
      res.statusCode,
    );
  }

  static StoreProduct fromJson(Map<String, dynamic> j) {
    T? pick<T extends Enum>(List<T> values, Object? name) {
      for (final v in values) {
        if (v.name == name) return v;
      }
      return null;
    }

    final cats = <StoreCategory>{
      for (final c in (j['categories'] as List? ?? const []))
        if (pick(StoreCategory.values, c) case final StoreCategory cat) cat,
    };
    return StoreProduct(
      variants: [
        for (final v in (j['variants'] as List? ?? const []))
          ProductVariant.fromJson(v as Map<String, dynamic>),
      ],
      id: j['id'] as String,
      name: j['name'] as String,
      nameAr: j['name_ar'] as String?,
      nursery: j['company'] as String,
      companyLogo: j['company_logo'] as String?,
      companyId: j['company_id']?.toString(),
      imageAsset: j['image_asset'] as String,
      modelAsset: j['model_asset'] as String?,
      description: LocalizedText(
        en: j['description_en'] as String? ?? '',
        ar: j['description_ar'] as String? ?? '',
      ),
      price: (j['price'] as num).toDouble(),
      oldPrice: (j['old_price'] as num?)?.toDouble(),
      basePrice: (j['base_price'] as num?)?.toDouble(),
      salePercent: (j['sale_percent'] as num?)?.toInt(),
      saleEnds: j['sale_ends'] == null
          ? null
          : DateTime.tryParse(j['sale_ends'].toString())?.toLocal(),
      rating: (j['rating'] as num?)?.toDouble() ?? 0,
      reviewCount: (j['review_count'] as num?)?.toInt() ?? 0,
      badgeLabel: j['badge_label'] as String? ?? '',
      stock: (j['stock'] as num?)?.toInt() ?? 0,
      approved: j['approved'] as bool? ?? true,
      categoryTags: cats,
      light: pick(PlantLight.values, j['light']),
      waterEveryDays: (j['water_every_days'] as num?)?.toInt(),
      difficulty: pick(PlantDifficulty.values, j['difficulty']),
      petSafe: j['pet_safe'] as bool?,
      treats: {
        for (final t in (j['treats'] as List? ?? const []))
          if (pick(PlantProblem.values, t) case final PlantProblem p) p,
      },
    );
  }
}
