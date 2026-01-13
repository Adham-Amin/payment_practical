import 'package:checkout/Features/checkout/data/datasource/checkout_remote_data_source.dart';
import 'package:checkout/Features/checkout/domain/repo/checkout_repo.dart';
import 'package:checkout/core/error/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

class CheckoutRepoImpl extends CheckoutRepo {
  final CheckoutRemoteDataSource checkoutRemoteDataSource;
  CheckoutRepoImpl({required this.checkoutRemoteDataSource});

  @override
  Future<Either<Failure, void>> paymentWithStripe(
      {required String amount,
      required String currency,
      required String customerId}) async {
    try {
      final ephermeralKeysEntity = await checkoutRemoteDataSource
          .getEphermeralkey(customerId: customerId);

      final paymentIntentsEntity =
          await checkoutRemoteDataSource.createPaymentIntent(
              amount: amount, currency: currency, customerId: customerId);

      await checkoutRemoteDataSource.initPaymentSheet(
          clinicSecret: paymentIntentsEntity.clientSecret,
          ephemeralKey: ephermeralKeysEntity.ephemeralKey,
          customerId: customerId);

      await checkoutRemoteDataSource.showPaymentSheet();

      return const Right(null);
    } on StripeException catch (e) {
      return Left(ServerFailure(errMessage: e.error.message.toString()));
    } catch (e) {
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }
}
