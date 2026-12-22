enum PaymentMethod {
  card,
  cash,
  wallet,
}
class CardModel {
  final String cardNumber;
  final String expiryDate;
  final String cvv;

  CardModel({
    required this.cardNumber,
    required this.expiryDate,
    required this.cvv,
  });
}
class PaymentModel {
  final PaymentMethod method;
  final CardModel? card;

  PaymentModel({
    required this.method,
    this.card,
  });
}