import 'package:flutter/material.dart';

import 'checkout_colors.dart';

class PaymentTile extends StatefulWidget {
  const PaymentTile({
    super.key,
    required this.icon,
    required this.label,
     this.selected=false,
    required this.onPress
  });

  final IconData icon;
  final String label;
  final bool selected;
  final Function() onPress;



  @override
  State<PaymentTile> createState() => _PaymentTileState();
}

class _PaymentTileState extends State<PaymentTile> {
  @override
  Widget build(BuildContext context) {
    return InkWell(onTap: widget.onPress,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: widget.selected ? CheckoutColors.selectedFill : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: widget.selected ? CheckoutColors.primary : CheckoutColors.border,
          ),
        ),
        child: Row(
          children: [
            Icon(
              widget.icon,
              color: widget.selected ? CheckoutColors.primary : CheckoutColors.textDark,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                widget.label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color:
                      widget.selected ? CheckoutColors.primary : CheckoutColors.textDark,
                ),
              ),
            ),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.selected ? CheckoutColors.primary : Colors.white,
                border: Border.all(
                  color:
                      widget.selected ? CheckoutColors.primary : CheckoutColors.border,
                ),
              ),
              child: widget.selected
                  ? const Center(
                      child: CircleAvatar(
                        radius: 4,
                        backgroundColor: Colors.white,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
