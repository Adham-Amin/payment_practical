import 'dart:developer';
import 'package:checkout/Features/checkout/data/models/ephermeral_keys_model/ephermeral_keys_model.dart';
import 'package:checkout/Features/checkout/data/models/payment_intents_model/payment_intents_model.dart';
import 'package:checkout/Features/checkout/domain/entities/ephermeral_keys_entity.dart';
import 'package:checkout/Features/checkout/domain/entities/payment_intents_entity.dart';
import 'package:checkout/core/utils/api_service.dart';
import 'package:checkout/core/utils/app_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

abstract class CheckoutRemoteDataSource {
  Future<EphermeralKeysEntity> getEphermeralkey({required String customerId});
  Future<PaymentIntentsEntity> createPaymentIntent({
    required String amount,
    required String currency,
    required String customerId,
  });
  Future<void> initPaymentSheet(
      {required String clinicSecret,
      required String ephemeralKey,
      required String customerId});
  Future<void> showPaymentSheet();
}

class CheckoutRemoteDataSourceImpl implements CheckoutRemoteDataSource {
  final ApiService apiService;
  CheckoutRemoteDataSourceImpl({required this.apiService});
  @override
  Future<EphermeralKeysEntity> getEphermeralkey(
      {required String customerId}) async {
    var response = await apiService
        .post(url: 'https://api.stripe.com/v1/ephemeral_keys', body: {
      'customer': customerId,
    }, headers: {
      'Authorization': "Bearer ${AppKeys.stripeSecreteKey}",
      'Content-Type': 'application/x-www-form-urlencoded',
      'Stripe-Version': '2023-10-16'
    });

    return EphermeralKeysModel.fromJson(response.data).toEntity();
  }

  @override
  Future<PaymentIntentsEntity> createPaymentIntent({
    required String amount,
    required String currency,
    required String customerId,
  }) async {
    var response = await apiService.post(
      url: 'https://api.stripe.com/v1/payment_intents',
      body: {
        'amount': amount,
        'currency': currency,
        'customer': customerId,
      },
      headers: {
        'Authorization': "Bearer ${AppKeys.stripeSecreteKey}",
        'Content-Type': 'application/x-www-form-urlencoded',
      },
    );

    return PaymentIntentsModel.fromJson(response.data).toEntity();
  }

  @override
  Future<void> initPaymentSheet(
      {required String clinicSecret,
      required String ephemeralKey,
      required String customerId}) async {
    try {
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          merchantDisplayName: 'Checkout Eng.Adham',
          paymentIntentClientSecret: clinicSecret,
          customerEphemeralKeySecret: ephemeralKey,
          customerId: customerId,
          style: ThemeMode.dark,
        ),
      );
    } catch (e) {
      log(e.toString());
      rethrow;
    }
  }

  @override
  Future<void> showPaymentSheet() async {
    await Stripe.instance.presentPaymentSheet();
  }
}
