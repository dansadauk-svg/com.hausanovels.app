import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';
import 'home_data.dart';

final homeDataProvider = FutureProvider<HomeData>((ref) async {
  ref.watch(authControllerProvider.select((state) => state.status));
  final response = await ref.watch(apiClientProvider).dio.get<Map<String, dynamic>>('/home');
  return HomeData.fromJson(response.data!);
});

