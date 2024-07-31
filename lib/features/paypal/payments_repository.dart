import 'package:yap/utils/base_repository.dart';

class PaymentsRepository with BaseRepository {
  PaymentsRepository._internal();

  /// Singleton instance of [PaymentsRepository].
  static PaymentsRepository get instance => _instance;

  static final _instance = PaymentsRepository._internal();

  Future<dynamic> getPayPalTxnInitDetails(
      {required double price, required int productId}) async {}
}
