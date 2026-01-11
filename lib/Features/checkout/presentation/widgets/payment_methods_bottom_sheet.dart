import 'package:checkout/Features/checkout/presentation/cubit/checkout_cubit.dart';
import 'package:checkout/Features/checkout/presentation/views/thank_you_view.dart';
import 'package:checkout/Features/checkout/presentation/widgets/payment_methods_list_view.dart';
import 'package:checkout/core/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PaymentMethodsBottomSheet extends StatelessWidget {
  const PaymentMethodsBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 16),
          const PaymentMethodsListView(),
          const SizedBox(height: 32),
          BlocConsumer<CheckoutCubit, CheckoutState>(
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
                onTap: () {
                  context.read<CheckoutCubit>().paymentWithStripe(
                      amount: '5000',
                      currency: 'USD',
                      customerId: 'cus_Tm1GecZZrAC07M');
                },
                text: 'Continue',
              );
            },
          )
        ],
      ),
    );
  }
}
