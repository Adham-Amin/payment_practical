import 'package:checkout/Features/checkout/data/models/transactions_request/amount.dart';
import 'package:checkout/Features/checkout/data/models/transactions_request/item.dart';
import 'package:checkout/Features/checkout/data/models/transactions_request/item_list.dart';
import 'package:checkout/Features/checkout/data/models/transactions_request/transactions_request.dart';
import 'package:checkout/Features/checkout/presentation/cubit/checkout_cubit.dart';
import 'package:checkout/Features/checkout/presentation/views/thank_you_view.dart';
import 'package:checkout/Features/checkout/presentation/widgets/payment_methods_list_view.dart';
import 'package:checkout/core/utils/app_keys.dart';
import 'package:checkout/core/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_paypal_payment/flutter_paypal_payment.dart';

class PaymentMethodsBottomSheet extends StatefulWidget {
  const PaymentMethodsBottomSheet({super.key});

  @override
  State<PaymentMethodsBottomSheet> createState() =>
      _PaymentMethodsBottomSheetState();
}

class _PaymentMethodsBottomSheetState extends State<PaymentMethodsBottomSheet> {
  bool isStripe = true;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 16),
          PaymentMethodsListView(
            onPaymentMethodChanged: (value) {
              isStripe = value;
              setState(() {});
            },
          ),
          const SizedBox(height: 32),
          ButtonWithConsumer(
            isStripe: isStripe,
          ),
        ],
      ),
    );
  }
}

class ButtonWithConsumer extends StatelessWidget {
  const ButtonWithConsumer({super.key, required this.isStripe});

  final bool isStripe;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CheckoutCubit, CheckoutState>(
      listener: (context, state) {
        if (state is CheckoutLoaded) {
          Navigator.pop(context);
          Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ThankYouView(),
              ));
        }
        if (state is CheckoutError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errMessage),
            ),
          );
        }
      },
      builder: (context, state) {
        return CustomButton(
          isLoading: state is CheckoutLoading,
          onTap: isStripe
              ? () {
                  context.read<CheckoutCubit>().paymentWithStripe(
                      amount: '5000',
                      currency: 'USD',
                      customerId: 'cus_Tm1GecZZrAC07M');
                }
              : () {
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (BuildContext context) => PaypalCheckoutView(
                      sandboxMode: true,
                      clientId: AppKeys.paypalClientId,
                      secretKey: AppKeys.paypalSecret,
                      transactions: [
                        TransactionsRequest(
                          amount: Amount(
                            currency: "USD",
                            total: "5000",
                          ),
                          description: "The payment transaction description.",
                          itemList: ItemList(
                            items: [
                              Item(
                                name: "A product",
                                quantity: 1,
                                price: "5000",
                                currency: "USD",
                              )
                            ],
                          ),
                        ).toJson()
                      ],
                      note: "Contact us for any questions on your order.",
                      onSuccess: (Map params) async {
                        Navigator.pop(context);
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ThankYouView(),
                          ),
                        );
                      },
                      onError: (error) {
                        Navigator.pop(context);
                        SnackBar snackBar = SnackBar(
                          content: Text("Error: $error"),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(snackBar);
                      },
                      onCancel: () {
                        Navigator.pop(context);
                        SnackBar snackBar = const SnackBar(
                          content: Text("Transaction Cancelled"),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(snackBar);
                      },
                    ),
                  ));
                },
          text: 'Continue',
        );
      },
    );
  }
}
