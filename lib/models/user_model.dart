class AddressModel {
  final String id;
  final String label; // e.g. "Home", "Work"
  final String fullName;
  final String phone;
  final String street;
  final String city;
  final String state;
  final String zip;
  final String country;
  final bool isDefault;

  AddressModel({
    required this.id,
    required this.label,
    required this.fullName,
    required this.phone,
    required this.street,
    required this.city,
    required this.state,
    required this.zip,
    required this.country,
    this.isDefault = false,
  });

  Map<String, dynamic> toJson() => {
        'label': label,
        'fullName': fullName,
        'phone': phone,
        'street': street,
        'city': city,
        'state': state,
        'zip': zip,
        'country': country,
        'isDefault': isDefault,
      };

  factory AddressModel.fromJson(String id, Map<String, dynamic> json) =>
      AddressModel(
        id: id,
        label: json['label'] ?? 'Home',
        fullName: json['fullName'] ?? '',
        phone: json['phone'] ?? '',
        street: json['street'] ?? '',
        city: json['city'] ?? '',
        state: json['state'] ?? '',
        zip: json['zip'] ?? '',
        country: json['country'] ?? '',
        isDefault: json['isDefault'] ?? false,
      );

  String get oneLiner => '$street, $city, $state $zip';
  String get twoLiner => '$fullName\n$street, $city, $state $zip, $country';

  AddressModel copyWith({bool? isDefault}) => AddressModel(
        id: id,
        label: label,
        fullName: fullName,
        phone: phone,
        street: street,
        city: city,
        state: state,
        zip: zip,
        country: country,
        isDefault: isDefault ?? this.isDefault,
      );
}

class PaymentCardModel {
  final String id;
  final String cardholderName;
  final String lastFour;
  final String expiryDate; // MM/YY
  final String cardType; // Visa, Mastercard, etc.
  final bool isDefault;

  PaymentCardModel({
    required this.id,
    required this.cardholderName,
    required this.lastFour,
    required this.expiryDate,
    required this.cardType,
    this.isDefault = false,
  });

  Map<String, dynamic> toJson() => {
        'cardholderName': cardholderName,
        'lastFour': lastFour,
        'expiryDate': expiryDate,
        'cardType': cardType,
        'isDefault': isDefault,
      };

  factory PaymentCardModel.fromJson(String id, Map<String, dynamic> json) =>
      PaymentCardModel(
        id: id,
        cardholderName: json['cardholderName'] ?? '',
        lastFour: json['lastFour'] ?? '****',
        expiryDate: json['expiryDate'] ?? '',
        cardType: json['cardType'] ?? 'Visa',
        isDefault: json['isDefault'] ?? false,
      );

  String get maskedNumber => '**** **** **** $lastFour';

  PaymentCardModel copyWith({bool? isDefault}) => PaymentCardModel(
        id: id,
        cardholderName: cardholderName,
        lastFour: lastFour,
        expiryDate: expiryDate,
        cardType: cardType,
        isDefault: isDefault ?? this.isDefault,
      );
}

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phone;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'phone': phone,
      };

  factory UserModel.fromJson(String uid, Map<String, dynamic> json) =>
      UserModel(
        uid: uid,
        name: json['name'] ?? '',
        email: json['email'] ?? '',
        phone: json['phone'] ?? '',
      );
}
