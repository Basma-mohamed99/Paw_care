import 'package:flutter/material.dart';

import 'checkout_colors.dart';

class CheckoutField extends StatelessWidget {
  TextEditingController controller;
   CheckoutField({super.key, required this.hint,required this.controller});

  final String hint;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color),
        );

    return TextField(
      controller: controller,
      style: const TextStyle(color: CheckoutColors.textDark),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: CheckoutColors.textDark.withValues(alpha: 0.4)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        enabledBorder: border(CheckoutColors.border),
        focusedBorder: border(CheckoutColors.primary),
      ),
    );
  }
}
