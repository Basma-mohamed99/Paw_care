import 'package:flutter/material.dart';

import 'checkout_field.dart';
import 'section_card.dart';
class DeliveryInfoSection extends StatefulWidget {
  final TextEditingController fullNameController;
  final TextEditingController addressController;
  final TextEditingController cityController;
  final TextEditingController postalCodeController;
  final TextEditingController phoneController;

  const DeliveryInfoSection({
    super.key,
    required this.fullNameController,
    required this.addressController,
    required this.cityController,
    required this.postalCodeController,
    required this.phoneController,
  });

  @override
  State<DeliveryInfoSection> createState() => _DeliveryInfoSectionState();
}

class _DeliveryInfoSectionState extends State<DeliveryInfoSection> {
  @override
  Widget build(BuildContext context) {
    return  SectionCard(
      title: 'Delivery Information',
      children: [
        CheckoutField(hint: 'Full name',controller:widget.fullNameController,),
        SizedBox(height: 12),
        CheckoutField(hint: 'Address',controller: widget.addressController,),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: CheckoutField(hint: 'City',controller: widget.cityController,)),
            SizedBox(width: 12),
            Expanded(child: CheckoutField(hint: 'Postal code',controller: widget.postalCodeController,)),
          ],
        ),
        SizedBox(height: 12),
        CheckoutField(hint: 'Phone number',controller: widget.phoneController,),
      ],
    );
  }
}
