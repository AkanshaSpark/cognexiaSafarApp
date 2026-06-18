import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../features/home/models/offer_model.dart';

class OffersApiService {
  OffersApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<List<OfferModel>> fetchOffers(String category) async {
    final response = await _client
        .get(
          Uri.parse('https://jsonplaceholder.typicode.com/posts?_limit=20'),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Unable to load offers');
    }

    final dynamic decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw Exception('Invalid offers response');
    }

    final offers = decoded
        .whereType<Map>()
        .map((item) {
          final offer = OfferModel.fromJson(item.cast<String, dynamic>());
          return OfferModel(
            id: offer.id,
            title: offer.title,
            subtitle: offer.subtitle,
            buttonText: offer.buttonText,
            category: offer.category,
            colorCode: offer.colorCode,
            imageType: offer.imageType,
            imageUrl: _imageUrlForOfferId(offer.id),
          );
        })
        .toList();

    if (category == 'On the Rise') {
      return offers;
    }

    return offers.where((offer) => offer.category == category).toList();
  }

  void dispose() {
    _client.close();
  }

  static String _imageUrlForOfferId(int id) {
    return switch (id) {
      1 => 'https://images.unsplash.com/photo-1436491865332-7a61a109cc05?w=400',
      2 => 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=400',
      3 => 'https://images.unsplash.com/photo-1585135497273-1a86b09fe70e?w=400',
      4 => 'https://images.unsplash.com/photo-1542296332-2e4473faf563?w=400',
      5 => 'https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?w=400',
      6 => 'https://images.unsplash.com/photo-1501854140801-50d01698950b?w=400',
      7 => 'https://images.unsplash.com/photo-1474487548417-781cb71495f3?w=400',
      8 => 'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?w=400',
      9 => 'https://images.unsplash.com/photo-1464037866556-6812c9d1c72e?w=400',
      10 => 'https://images.unsplash.com/photo-1571003123894-1f0594d2b5d9?w=400',
      11 => 'https://images.unsplash.com/photo-1524492412937-b28074a5d7da?w=400',
      12 => 'https://images.unsplash.com/photo-1570125909232-eb263c188f7e?w=400',
      13 => 'https://images.unsplash.com/photo-1601643157091-ce5c665179ab?w=400',
      14 => 'https://images.unsplash.com/photo-1537984822441-cff330075342?w=400',
      15 => 'https://images.unsplash.com/photo-1578589315522-9e5521b9c158?w=400',
      16 => 'https://images.unsplash.com/photo-1540541338287-41700207dee6?w=400',
      17 => 'https://images.unsplash.com/photo-1602216056096-3b40cc0c9944?w=400',
      18 => 'https://images.unsplash.com/photo-1464219789935-c2d9d9aba644?w=400',
      19 => 'https://images.unsplash.com/photo-1532105956626-9569c03602f6?w=400',
      20 => 'https://images.unsplash.com/photo-1519641471654-76ce0107ad1b?w=400',
      _ => 'https://images.unsplash.com/photo-1488646953014-85cb44e25828?w=400',
    };
  }
}
