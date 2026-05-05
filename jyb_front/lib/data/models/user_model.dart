// data/models/user_model.dart
class UserModel {
  final dynamic id;
  final String name;
  final String email;
  final String phone;
  final String? avatarUrl;
  final List<AddressModel> addresses;
  final List<String> savedCards;
  final Map<String, dynamic> preferences;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.avatarUrl,
    required this.addresses,
    required this.savedCards,
    required this.preferences,
  });

  static UserModel getMockUser() {
    return UserModel(
      id: 1,
      name: 'John Doe',
      email: 'john.doe@example.com',
      phone: '+1 234-567-8900',
      avatarUrl: 'https://images.pexels.com/photos/220453/pexels-photo-220453.jpeg?w=150',
      addresses: [
        AddressModel(
          id: 1,
          label: 'Home',
          address: '123 Main Street, Apt 4B',
          city: 'Downtown',
          state: 'NY',
          zipCode: '10001',
          isDefault: true,
        ),
        AddressModel(
          id: 2,
          label: 'Work',
          address: '456 Office Park, Floor 3',
          city: 'Midtown',
          state: 'NY',
          zipCode: '10002',
          isDefault: false,
        ),
      ],
      savedCards: ['**** **** **** 1234', '**** **** **** 5678'],
      preferences: {
        'notifications': true,
        'emailUpdates': true,
        'darkMode': false,
        'language': 'English',
      },
    );
  }
}

class AddressModel {
  final dynamic id;
  final String label;
  final String address;
  final String city;
  final String state;
  final String zipCode;
  bool isDefault;

  AddressModel({
    required this.id,
    required this.label,
    required this.address,
    required this.city,
    required this.state,
    required this.zipCode,
    this.isDefault = false,
  });

  String get fullAddress => '$address, $city, $state $zipCode';
}