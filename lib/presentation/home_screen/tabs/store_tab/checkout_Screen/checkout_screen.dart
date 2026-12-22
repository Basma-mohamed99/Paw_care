import 'package:flutter/material.dart';
import 'package:paw_care/models/delivery_model.dart';
import 'package:paw_care/models/payment_model.dart';
import 'package:paw_care/presentation/home_screen/tabs/store_tab/checkout_Screen/widgets/card_validator.dart';
import 'package:paw_care/presentation/home_screen/tabs/store_tab/checkout_Screen/widgets/checkout_colors.dart';
import 'package:paw_care/provider/cart_item_provider.dart';
import 'package:provider/provider.dart';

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
    });
  }

  void onPressCashOnDelivery() {
    setState(() {
      selectedCashOnDelivery = true;
      selectedToCredit = false;
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
  }

  Future<void> _clearCart() async {
    await context.read<CartItemProvider>().clearCart();
  }

  void _clearForm() {
    fullNameController.clear();
    addressController.clear();
    cityController.clear();
    postalCodeController.clear();
    phoneController.clear();

    cardNumberController.clear();
    expiryDateController.clear();
    cvvController.clear();

    cardModel = null;
  }

  Future<void> placeOrder() async {
    if (!selectedToCredit && !selectedCashOnDelivery) {
      _showError('Please choose a payment method');
      return;
    }

    if (selectedToCredit) {
      final error = CardValidators.cardNumber(cardNumberController.text) ??
          CardValidators.expiryDate(expiryDateController.text) ??
          CardValidators.cvv(cvvController.text);

      if (error != null) {
        _showError(error);
        return;
      }

      cardModel = CardModel(
        cardNumber: cardNumberController.text.replaceAll(RegExp(r'[\s-]'), ''),
        expiryDate: expiryDateController.text.trim(),
        cvv: cvvController.text.trim(),
      );
    } else {
      cardModel = null;
    }

    deliveryModel = DeliveryModel(
      fullName: fullNameController.text.trim(),
      address: addressController.text.trim(),
      city: cityController.text.trim(),
      postalCode: postalCodeController.text.trim(),
      phoneNumber: phoneController.text.trim(),
    );

    // TODO: ابعتي الأوردر للـ backend هنا واستني النتيجة قبل اللي تحت

    await _clearCart();
    _clearForm();

    if (!mounted) return;

    // نمسك الـ messenger قبل الرجوع علشان السنك بار يفضل ظاهر بعد الـ pop
    final messenger = ScaffoldMessenger.of(context);

    if (Navigator.canPop(context)) {
      Navigator.pop(context); // يرجع للكارت (وهتبقى فاضية)
    }

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Order placed successfully 🎉'),
          backgroundColor: Colors.green,
        ),
      );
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
                  onPressToCredit: onPressToCredit,
                  onPressCashOnDelivery: onPressCashOnDelivery,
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