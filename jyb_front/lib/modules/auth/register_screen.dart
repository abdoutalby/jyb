// modules/auth/register_screen.dart
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';
import 'package:jyb_app/modules/auth/auth_controller.dart';
import 'package:jyb_app/widgets/jyb_global_app_widgets.dart';
import 'package:jyb_app/core/theme/app_theme.dart';

enum RegistrationStep { roleSelection, registration }

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  RegistrationStep _currentStep = RegistrationStep.roleSelection;
  String? _selectedRole; // 'customer' or 'driver'

  // Customer Form Controllers
  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _customerEmailController =
      TextEditingController();
  final TextEditingController _customerPhoneController =
      TextEditingController();
  final TextEditingController _customerPasswordController =
      TextEditingController();
  final TextEditingController _customerConfirmPasswordController =
      TextEditingController();

  // Customer Form Errors
  String? _customerNameError;
  String? _customerEmailError;
  String? _customerPhoneError;
  String? _customerPasswordError;
  String? _customerConfirmPasswordError;

  // Customer Password Visibility
  bool _isCustomerPasswordVisible = false;
  bool _isCustomerConfirmPasswordVisible = false;

  // Driver Form Controllers
  final TextEditingController _driverNameController = TextEditingController();
  final TextEditingController _driverEmailController = TextEditingController();
  final TextEditingController _driverPhoneController = TextEditingController();
  final TextEditingController _driverPasswordController =
      TextEditingController();
  final TextEditingController _driverConfirmPasswordController =
      TextEditingController();
  final TextEditingController _driverLicenseController =
      TextEditingController();
  final TextEditingController _driverZoneController =
      TextEditingController();

  // Driver Form Errors
  String? _driverNameError;
  String? _driverEmailError;
  String? _driverPhoneError;
  String? _driverPasswordError;
  String? _driverConfirmPasswordError;
  String? _driverLicenseError;
  String? _driverZoneError;

  // Driver Password Visibility
  bool _isDriverPasswordVisible = false;
  bool _isDriverConfirmPasswordVisible = false;
  String _selectedVehicleType = 'BIKE';

  // Terms Agreement
  bool _agreeToTerms = false;
  String? _termsError;

  @override
  void dispose() {
    _customerNameController.dispose();
    _customerEmailController.dispose();
    _customerPhoneController.dispose();
    _customerPasswordController.dispose();
    _customerConfirmPasswordController.dispose();
    _driverNameController.dispose();
    _driverEmailController.dispose();
    _driverPhoneController.dispose();
    _driverPasswordController.dispose();
    _driverConfirmPasswordController.dispose();
    _driverLicenseController.dispose();
    _driverZoneController.dispose();
    super.dispose();
  }

  void _selectRole(String role) {
    setState(() {
      _selectedRole = role;
      _currentStep = RegistrationStep.registration;
      _clearCustomerErrors();
      _clearDriverErrors();
      _termsError = null;
    });
  }

  void _goBackToRoleSelection() {
    setState(() {
      _currentStep = RegistrationStep.roleSelection;
      _selectedRole = null;
      _clearCustomerErrors();
      _clearDriverErrors();
      _termsError = null;
    });
  }

  void _clearCustomerErrors() {
    _customerNameError = null;
    _customerEmailError = null;
    _customerPhoneError = null;
    _customerPasswordError = null;
    _customerConfirmPasswordError = null;
  }

  void _clearDriverErrors() {
    _driverNameError = null;
    _driverEmailError = null;
    _driverPhoneError = null;
    _driverPasswordError = null;
    _driverConfirmPasswordError = null;
    _driverLicenseError = null;
    _driverZoneError = null;
  }

  bool _validateCustomerForm() {
    setState(() {
      _clearCustomerErrors();
      _termsError = null;

      if (_customerNameController.text.trim().isEmpty) {
        _customerNameError = 'Full name is required';
      } else if (_customerNameController.text.trim().length < 2) {
        _customerNameError = 'Name must be at least 2 characters';
      }

      final email = _customerEmailController.text.trim();
      if (email.isEmpty) {
        _customerEmailError = 'Email is required';
      } else if (!GetUtils.isEmail(email)) {
        _customerEmailError = 'Enter a valid email address';
      }

      final phone = _customerPhoneController.text.trim();
      if (phone.isEmpty) {
        _customerPhoneError = 'Phone number is required';
      } else if (!RegExp(r'^[0-9]{8,11}$').hasMatch(phone)) {
        _customerPhoneError = 'Enter a valid phone number (8-11 digits)';
      }

      final password = _customerPasswordController.text;
      if (password.isEmpty) {
        _customerPasswordError = 'Password is required';
      } else if (password.length < 8) {
        _customerPasswordError = 'Password must be at least 8 characters';
      } else if (!RegExp(r'^(?=.*[A-Za-z])(?=.*\d)').hasMatch(password)) {
        _customerPasswordError =
            'Password must contain at least one letter and one number';
      }

      final confirm = _customerConfirmPasswordController.text;
      if (confirm.isEmpty) {
        _customerConfirmPasswordError = 'Please confirm your password';
      } else if (confirm != password) {
        _customerConfirmPasswordError = 'Passwords do not match';
      }

      if (!_agreeToTerms) {
        _termsError = 'You must agree to the Terms of Service';
      }
    });
    return _customerNameError == null &&
        _customerEmailError == null &&
        _customerPhoneError == null &&
        _customerPasswordError == null &&
        _customerConfirmPasswordError == null &&
        _termsError == null;
  }

  bool _validateDriverForm() {
    setState(() {
      _clearDriverErrors();
      _termsError = null;

      if (_driverNameController.text.trim().isEmpty) {
        _driverNameError = 'Full name is required';
      } else if (_driverNameController.text.trim().length < 2) {
        _driverNameError = 'Name must be at least 2 characters';
      }

      final email = _driverEmailController.text.trim();
      if (email.isEmpty) {
        _driverEmailError = 'Email is required';
      } else if (!GetUtils.isEmail(email)) {
        _driverEmailError = 'Enter a valid email address';
      }

      final phone = _driverPhoneController.text.trim();
      if (phone.isEmpty) {
        _driverPhoneError = 'Phone number is required';
      } else if (!RegExp(r'^[0-9]{8,11}$').hasMatch(phone)) {
        _driverPhoneError = 'Enter a valid phone number (8-11 digits)';
      }

      final license = _driverLicenseController.text.trim();
      if (license.isEmpty) {
        _driverLicenseError = 'Driver\'s license number is required';
      } else if (license.length < 5) {
        _driverLicenseError = 'License number must be at least 5 characters';
      }

      final zone = _driverZoneController.text.trim();
      if (zone.isEmpty) {
        _driverZoneError = 'Delivery zone is required';
      }

      final password = _driverPasswordController.text;
      if (password.isEmpty) {
        _driverPasswordError = 'Password is required';
      } else if (password.length < 8) {
        _driverPasswordError = 'Password must be at least 8 characters';
      } else if (!RegExp(r'^(?=.*[A-Za-z])(?=.*\d)').hasMatch(password)) {
        _driverPasswordError =
            'Password must contain at least one letter and one number';
      }

      final confirm = _driverConfirmPasswordController.text;
      if (confirm.isEmpty) {
        _driverConfirmPasswordError = 'Please confirm your password';
      } else if (confirm != password) {
        _driverConfirmPasswordError = 'Passwords do not match';
      }

      if (!_agreeToTerms) {
        _termsError = 'You must agree to the Terms of Service';
      }
    });
    return _driverNameError == null &&
        _driverEmailError == null &&
        _driverPhoneError == null &&
        _driverLicenseError == null &&
        _driverZoneError == null &&
        _driverPasswordError == null &&
        _driverConfirmPasswordError == null &&
        _termsError == null;
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AuthController>(
      builder: (controller) {
        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    Get.width * 0.06,
                    Get.height * 0.02,
                    Get.width * 0.06,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton(
                        onPressed:
                            _currentStep == RegistrationStep.roleSelection
                            ? controller.goToLogin
                            : _goBackToRoleSelection,
                        icon: const Icon(Iconsax.arrow_left),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      SizedBox(height: Get.height * 0.025),
                      const JybText(
                        'Create Account',
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                      SizedBox(height: Get.height * 0.01),
                      JybText(
                        'Sign up to get started with JYB Food Delivery',
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                      ),
                      SizedBox(height: Get.height * 0.04),
                    ],
                  ),
                ),
                Expanded(
                  child: _currentStep == RegistrationStep.roleSelection
                      ? _buildRoleSelection(controller)
                      : _buildRegistrationForm(controller),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRoleSelection(AuthController controller) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: Get.width * 0.06),
      child: Column(
        children: [
          SizedBox(height: Get.height * 0.05),
          _buildRoleCard(
            title: 'Customer',
            description: 'Order food from your favorite restaurants',
            icon: Iconsax.profile_circle,
            color: AppTheme.primaryColor,
            onTap: () => _selectRole('customer'),
          ),
          SizedBox(height: Get.height * 0.03),
          _buildRoleCard(
            title: 'Driver',
            description: 'Deliver food and earn money',
            icon: Iconsax.truck_fast,
            color: Colors.orange,
            onTap: () => _selectRole('driver'),
          ),
          SizedBox(height: Get.height * 0.04),
          _buildSignInRow(controller),
        ],
      ),
    );
  }

  Widget _buildRoleCard({
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(Get.width * 0.05),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(Get.width * 0.03),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: Get.width * 0.08, color: color),
            ),
            SizedBox(width: Get.width * 0.04),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  JybText(title, fontSize: 18, fontWeight: FontWeight.bold),
                  SizedBox(height: Get.height * 0.005),
                  JybText(
                    description,
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                ],
              ),
            ),
            Icon(
              Iconsax.arrow_right_3,
              size: Get.width * 0.045,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRegistrationForm(AuthController controller) {
    if (_selectedRole == 'customer') return _buildCustomerForm(controller);
    if (_selectedRole == 'driver') return _buildDriverForm(controller);
    return const SizedBox.shrink();
  }

  Widget _buildCustomerForm(AuthController controller) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: Get.width * 0.06),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          JybTextField(
            label: 'Full Name',
            hint: 'Enter your full name',
            controller: _customerNameController,
            prefixIcon: Iconsax.profile_circle,
            errorText: _customerNameError,
          ),
          SizedBox(height: Get.height * 0.025),
          JybTextField(
            label: 'Email',
            hint: 'Enter your email',
            controller: _customerEmailController,
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Iconsax.sms,
            errorText: _customerEmailError,
          ),
          SizedBox(height: Get.height * 0.025),
          JybTextField(
            label: 'Phone Number',
            hint: 'Enter your phone number',
            controller: _customerPhoneController,
            keyboardType: TextInputType.phone,
            prefixIcon: Iconsax.call,
            errorText: _customerPhoneError,
          ),
          SizedBox(height: Get.height * 0.025),
          JybTextField(
            label: 'Password',
            hint: 'Create a password (min. 8 characters)',
            controller: _customerPasswordController,
            obscureText: !_isCustomerPasswordVisible,
            prefixIcon: Iconsax.lock,
            suffixIcon: _isCustomerPasswordVisible
                ? Iconsax.eye_slash
                : Iconsax.eye,
            onSuffixTap: () => setState(
              () => _isCustomerPasswordVisible = !_isCustomerPasswordVisible,
            ),
            errorText: _customerPasswordError,
          ),
          SizedBox(height: Get.height * 0.025),
          JybTextField(
            label: 'Confirm Password',
            hint: 'Confirm your password',
            controller: _customerConfirmPasswordController,
            obscureText: !_isCustomerConfirmPasswordVisible,
            prefixIcon: Iconsax.lock,
            suffixIcon: _isCustomerConfirmPasswordVisible
                ? Iconsax.eye_slash
                : Iconsax.eye,
            onSuffixTap: () => setState(
              () => _isCustomerConfirmPasswordVisible =
                  !_isCustomerConfirmPasswordVisible,
            ),
            errorText: _customerConfirmPasswordError,
          ),
          SizedBox(height: Get.height * 0.015),
          _buildTermsCheckbox(),
          if (_termsError != null)
            Padding(
              padding: EdgeInsets.only(top: Get.height * 0.01),
              child: JybText(_termsError!, fontSize: 12, color: Colors.red),
            ),
          SizedBox(height: Get.height * 0.04),
          JybPrimaryButton(
            text: 'Sign Up as Customer',
            onPressed: () => _registerCustomer(controller),
            isLoading: controller.isLoading.value,
          ),
          SizedBox(height: Get.height * 0.03),
          _buildSignInRow(controller),
          SizedBox(height: Get.height * 0.02),
        ],
      ),
    );
  }

  Widget _buildDriverForm(AuthController controller) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: Get.width * 0.06),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          JybTextField(
            label: 'Full Name',
            hint: 'Enter your full name',
            controller: _driverNameController,
            prefixIcon: Iconsax.profile_circle,
            errorText: _driverNameError,
          ),
          SizedBox(height: Get.height * 0.025),
          JybTextField(
            label: 'Email',
            hint: 'Enter your email',
            controller: _driverEmailController,
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Iconsax.sms,
            errorText: _driverEmailError,
          ),
          SizedBox(height: Get.height * 0.025),
          JybTextField(
            label: 'Phone Number',
            hint: 'Enter your phone number',
            controller: _driverPhoneController,
            keyboardType: TextInputType.phone,
            prefixIcon: Iconsax.call,
            errorText: _driverPhoneError,
          ),
          SizedBox(height: Get.height * 0.025),
          JybTextField(
            label: 'Driver\'s License Number',
            hint: 'Enter your driver\'s license number',
            controller: _driverLicenseController,
            prefixIcon: Iconsax.card,
            errorText: _driverLicenseError,
          ),
          SizedBox(height: Get.height * 0.025),
          const JybText(
            'Vehicle Type',
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          SizedBox(height: Get.height * 0.01),
          DropdownButtonFormField<String>(
            value: _selectedVehicleType,
            decoration: InputDecoration(
              hintText: 'Select vehicle type',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Iconsax.truck_fast),
            ),
            items: const [
              DropdownMenuItem(value: 'BIKE', child: Text('Bike')),
              DropdownMenuItem(value: 'MOTORCYCLE', child: Text('Motorcycle')),
              DropdownMenuItem(value: 'CAR', child: Text('Car')),
            ],
            onChanged: (val) {
              if (val != null) {
                setState(() {
                  _selectedVehicleType = val;
                });
              }
            },
          ),
          SizedBox(height: Get.height * 0.025),
          JybTextField(
            label: 'Delivery Zone',
            hint: 'e.g., Downtown, North Side',
            controller: _driverZoneController,
            prefixIcon: Iconsax.map,
            errorText: _driverZoneError,
          ),
          SizedBox(height: Get.height * 0.025),
          JybTextField(
            label: 'Password',
            hint: 'Create a password (min. 8 characters)',
            controller: _driverPasswordController,
            obscureText: !_isDriverPasswordVisible,
            prefixIcon: Iconsax.lock,
            suffixIcon: _isDriverPasswordVisible
                ? Iconsax.eye_slash
                : Iconsax.eye,
            onSuffixTap: () => setState(
              () => _isDriverPasswordVisible = !_isDriverPasswordVisible,
            ),
            errorText: _driverPasswordError,
          ),
          SizedBox(height: Get.height * 0.025),
          JybTextField(
            label: 'Confirm Password',
            hint: 'Confirm your password',
            controller: _driverConfirmPasswordController,
            obscureText: !_isDriverConfirmPasswordVisible,
            prefixIcon: Iconsax.lock,
            suffixIcon: _isDriverConfirmPasswordVisible
                ? Iconsax.eye_slash
                : Iconsax.eye,
            onSuffixTap: () => setState(
              () => _isDriverConfirmPasswordVisible =
                  !_isDriverConfirmPasswordVisible,
            ),
            errorText: _driverConfirmPasswordError,
          ),
          SizedBox(height: Get.height * 0.015),
          _buildTermsCheckbox(),
          if (_termsError != null)
            Padding(
              padding: EdgeInsets.only(top: Get.height * 0.01),
              child: JybText(_termsError!, fontSize: 12, color: Colors.red),
            ),
          SizedBox(height: Get.height * 0.04),
          JybPrimaryButton(
            text: 'Sign Up as Driver',
            onPressed: () => _registerDriver(controller),
            isLoading: controller.isLoading.value,
          ),
          SizedBox(height: Get.height * 0.03),
          _buildSignInRow(controller),
          SizedBox(height: Get.height * 0.02),
        ],
      ),
    );
  }

  Widget _buildTermsCheckbox() {
    return Row(
      children: [
        SizedBox(
          width: 20,
          height: 20,
          child: Checkbox(
            value: _agreeToTerms,
            onChanged: (value) {
              setState(() {
                _agreeToTerms = value ?? false;
                if (_agreeToTerms) _termsError = null;
              });
            },
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
        const JybHorizontalSpace(8),
        Expanded(
          child: JybText(
            'I agree to the Terms of Service and Privacy Policy',
            fontSize: 12,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildSignInRow(AuthController controller) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        JybText('Already have an account? ', color: AppTheme.textSecondary),
        GestureDetector(
          onTap: controller.goToLogin,
          child: const JybText(
            'Sign In',
            color: AppTheme.primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  void _registerCustomer(AuthController controller) {
    if (!_validateCustomerForm()) return;
    controller.registerWithData({
      'name': _customerNameController.text.trim(),
      'email': _customerEmailController.text.trim(),
      'phone': _customerPhoneController.text.trim(),
      'password': _customerPasswordController.text,
      'role': 'CUSTOMER',
    });
  }

  void _registerDriver(AuthController controller) {
    if (!_validateDriverForm()) return;
    controller.registerWithData({
      'name': _driverNameController.text.trim(),
      'email': _driverEmailController.text.trim(),
      'phone': _driverPhoneController.text.trim(),
      'password': _driverPasswordController.text,
      'role': 'DRIVER',
      'driverLicense': _driverLicenseController.text.trim(),
      'vehicleType': _selectedVehicleType,
      'zone': _driverZoneController.text.trim(),
    });
  }
}
