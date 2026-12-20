
import 'package:flutter/material.dart';
import 'package:paw_care/models/delivery_model.dart';
import 'package:paw_care/models/payment_model.dart';
import 'package:paw_care/presentation/home_screen/tabs/store_tab/checkout_Screen/widgets/checkout_colors.dart';

import 'widgets/checkout_header.dart';
import 'widgets/delivery_info_section.dart';
import 'widgets/payment_method_section.dart';
import 'widgets/place_order_button.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  DeliveryModel? deliveryModel;
  CardModel? cardModel;

  bool selectedVodafone = false;
  bool selectedToCredit = false;
  bool selectedCashOnDelivery = false;

  final fullNameController = TextEditingController();
  final addressController = TextEditingController();
  final cityController = TextEditingController();
  final postalCodeController = TextEditingController();
  final phoneController = TextEditingController();

  final cardNumberController = TextEditingController();
  final expiryDateController = TextEditingController();
  final cvvController = TextEditingController();

  void onPressToCredit() {
    setState(() {
      selectedToCredit = true;
      selectedCashOnDelivery = false;
      selectedVodafone = false;
    });
  }

  // اختيار Cash
  void onPressCashOnDelivery() {
    setState(() {
      selectedCashOnDelivery = true;
      selectedToCredit = false;
      selectedVodafone = false;
    });
  }

  // اختيار Vodafone Cash
  void onPressVodafone() {
    setState(() {
      selectedVodafone = true;
      selectedToCredit = false;
      selectedCashOnDelivery = false;
    });
  }

  void placeOrder() {
    deliveryModel = DeliveryModel(
      fullName: fullNameController.text.trim(),
      address: addressController.text.trim(),
      city: cityController.text.trim(),
      postalCode: postalCodeController.text.trim(),
      phoneNumber: phoneController.text.trim(),
    );

    if (selectedToCredit) {
      cardModel = CardModel(
        cardNumber: cardNumberController.text.trim(),
        expiryDate: expiryDateController.text.trim(),
        cvv: cvvController.text.trim(),
      );

      print(cardModel!.cardNumber);
    }

    print(deliveryModel?.fullName);

  }

  @override
  void dispose() {
    fullNameController.dispose();
    addressController.dispose();
    cityController.dispose();
    postalCodeController.dispose();
    phoneController.dispose();

    cardNumberController.dispose();
    expiryDateController.dispose();
    cvvController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CheckoutColors.background,
      body: Column(
        children: [
          const CheckoutHeader(),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                DeliveryInfoSection(
                  fullNameController: fullNameController,
                  addressController: addressController,
                  cityController: cityController,
                  postalCodeController: postalCodeController,
                  phoneController: phoneController,
                ),

                const SizedBox(height: 16),

                PaymentMethodSection(
                  cardNumberController: cardNumberController,
                  expiryDateController: expiryDateController,
                  cvvController: cvvController,

                  selectedToCredit: selectedToCredit,
                  selectedCashOnDelivery: selectedCashOnDelivery,
                  selectedVodafone: selectedVodafone,

                  onPressToCredit: onPressToCredit,
                  onPressCashOnDelivery: onPressCashOnDelivery,
                  onPressVodafone: onPressVodafone,
                ),
              ],
            ),
          ),

          PlaceOrderButton(
            onPress: placeOrder,
          ),
        ],
      ),
    );
  }
}
