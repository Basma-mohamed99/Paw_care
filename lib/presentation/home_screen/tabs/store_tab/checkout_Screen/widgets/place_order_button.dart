import 'package:flutter/material.dart';

import 'checkout_colors.dart';

class PlaceOrderButton extends StatelessWidget {
    Function() onPress;
   PlaceOrderButton({super.key ,required this.onPress});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: FilledButton(
            onPressed: onPress,
            style: FilledButton.styleFrom(
              backgroundColor: CheckoutColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: const Text(
              'Place Order',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }
}
