
import 'package:flutter/material.dart';

import 'checkout_field.dart';
import 'payment_tile.dart';
import 'section_card.dart';

class PaymentMethodSection extends StatelessWidget {
  final TextEditingController cardNumberController;
  final TextEditingController expiryDateController;
  final TextEditingController cvvController;

  final bool selectedToCredit;
  final bool selectedCashOnDelivery;
  final bool selectedVodafone;

  final VoidCallback onPressToCredit;
  final VoidCallback onPressCashOnDelivery;
  final VoidCallback onPressVodafone;

  const PaymentMethodSection({
    super.key,
    required this.cardNumberController,
    required this.expiryDateController,
    required this.cvvController,
    required this.selectedToCredit,
    required this.selectedCashOnDelivery,
    required this.selectedVodafone,
    required this.onPressToCredit,
    required this.onPressCashOnDelivery,
    required this.onPressVodafone,
  });

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Payment Method',
      children: [
        PaymentTile(
          onPress: onPressToCredit,
          selected: selectedToCredit,
          icon: Icons.credit_card,
          label: 'Credit / Debit Card',
        ),

        const SizedBox(height: 10),

        PaymentTile(
          onPress: onPressCashOnDelivery,
          selected: selectedCashOnDelivery,
          icon: Icons.payments_outlined,
          label: 'Cash on Delivery',
        ),

        const SizedBox(height: 10),

        PaymentTile(
          onPress: onPressVodafone,
          selected: selectedVodafone,
          icon: Icons.phone_android,
          label: 'Vodafone Cash / Fawry',
        ),

        const SizedBox(height: 16),

        if (selectedToCredit) ...[
          CheckoutField(
            hint: 'Card number',
            controller: cardNumberController,
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: CheckoutField(
                  hint: 'MM/YY',
                  controller: expiryDateController,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: CheckoutField(
                  hint: 'CVV',
                  controller: cvvController,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
