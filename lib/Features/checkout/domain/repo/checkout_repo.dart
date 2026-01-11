import 'package:checkout/core/error/failure.dart';
import 'package:dartz/dartz.dart';

abstract class CheckoutRepo {
  Future<Either<Failure, void>> paymentWithStripe(
      {required String amount,
      required String currency,
      required String customerId});
}
