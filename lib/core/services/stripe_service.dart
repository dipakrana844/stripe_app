import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

abstract class StripeService {
  /// Initializes the Payment Sheet with the provided client secret.
  Future<void> initPaymentSheet({
    required String clientSecret,
    required String merchantDisplayName,
  });

  /// Presents the Stripe Payment Sheet to the user.
  Future<void> presentPaymentSheet();
}

class StripeServiceImpl implements StripeService {
  @override
  Future<void> initPaymentSheet({
    required String clientSecret,
    required String merchantDisplayName,
  }) async {
    await Stripe.instance.initPaymentSheet(
      paymentSheetParameters: SetupPaymentSheetParameters(
        paymentIntentClientSecret: clientSecret,
        merchantDisplayName: merchantDisplayName,
        style: ThemeMode.system,
      ),
    );
  }

  @override
  Future<void> presentPaymentSheet() async {
    await Stripe.instance.presentPaymentSheet();
  }
}
