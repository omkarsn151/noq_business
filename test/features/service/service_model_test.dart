import 'package:flutter_test/flutter_test.dart';
import 'package:noq_business/features/service/data/service_model.dart';

Map<String, dynamic> _json({Object? isPopular, Object? popularRank}) => {
  'id': '0193c1e0-6f81-9233-d4e5-5a6b7c8d9e0f',
  'sub_category_id': null,
  'name': "Women's Haircut",
  'description': null,
  'duration_minutes': 45,
  'price': '499.00',
  'currency_code': 'INR',
  'is_active': true,
  'is_popular': isPopular,
  'popular_rank': popularRank,
  'images': {'thumbnails': [], 'banners': []},
};

void main() {
  test('parses a popular service with its rank', () {
    final service = ServiceModel.fromJson(_json(isPopular: true, popularRank: 3));
    expect(service.isPopular, isTrue);
    expect(service.popularRank, 3);
  });

  test('parses a non-popular service with a null rank', () {
    final service = ServiceModel.fromJson(_json(isPopular: false));
    expect(service.isPopular, isFalse);
    expect(service.popularRank, isNull);
  });

  test('treats a missing is_popular as not popular', () {
    final json = _json()..remove('is_popular')..remove('popular_rank');
    final service = ServiceModel.fromJson(json);
    expect(service.isPopular, isFalse);
    expect(service.popularRank, isNull);
  });
}
