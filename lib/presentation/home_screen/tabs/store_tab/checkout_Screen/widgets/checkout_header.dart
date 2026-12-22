import 'package:flutter/material.dart';

import 'checkout_colors.dart';

class CheckoutHeader extends StatelessWidget {
  const CheckoutHeader({super.key, this.title = 'Checkout'});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: CheckoutColors.primary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Row(
            children: [
              InkWell(onTap: () {
                Navigator.pop(context);
                print("x");
                            },
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.chevron_left,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
