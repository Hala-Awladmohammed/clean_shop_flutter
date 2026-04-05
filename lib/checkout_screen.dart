import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'auth_provider.dart';
import 'order_service.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _countryController = TextEditingController(text: 'السعودية');
  final _stateController = TextEditingController();
  final _zipCodeController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final userInfo = context.read<AuthProvider>().userInfo;
    if (userInfo != null) {
      _nameController.text = userInfo['fullName'] ?? '';
    }
  }

  Future<void> _createOrder() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      final authProvider = context.read<AuthProvider>();
      try {
        final order = await OrderService().createOrder(
          token: authProvider.token!,
          customerName: _nameController.text,
          phone: _phoneController.text,
          address: _addressController.text,
          city: _cityController.text,
          country: _countryController.text,
          state: _stateController.text,
          zipCode: _zipCodeController.text,
        );
        if (mounted) {
          Navigator.pushNamed(context, '/order_confirmation', arguments: order);
        }
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الدفع')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'الاسم الكامل'),
                textDirection: TextDirection.rtl,
                validator: (value) => value?.isEmpty ?? true ? 'الرجاء إدخال الاسم' : null,
              ),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'رقم الهاتف'),
                textDirection: TextDirection.rtl,
                validator: (value) => value?.isEmpty ?? true ? 'الرجاء إدخال رقم الهاتف' : null,
              ),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: 'العنوان'),
                textDirection: TextDirection.rtl,
                maxLines: 2,
                validator: (value) => value?.isEmpty ?? true ? 'الرجاء إدخال العنوان' : null,
              ),
              TextFormField(
                controller: _cityController,
                decoration: const InputDecoration(labelText: 'المدينة'),
                textDirection: TextDirection.rtl,
                validator: (value) => value?.isEmpty ?? true ? 'الرجاء إدخال المدينة' : null,
              ),
              TextFormField(
                controller: _countryController,
                decoration: const InputDecoration(labelText: 'الدولة'),
                textDirection: TextDirection.rtl,
                validator: (value) => value?.isEmpty ?? true ? 'الرجاء إدخال الدولة' : null,
              ),
              TextFormField(
                controller: _stateController,
                decoration: const InputDecoration(labelText: 'المنطقة'),
                textDirection: TextDirection.rtl,
                validator: (value) => value?.isEmpty ?? true ? 'الرجاء إدخال المنطقة' : null,
              ),
              TextFormField(
                controller: _zipCodeController,
                decoration: const InputDecoration(labelText: 'الرمز البريدي'),
                textDirection: TextDirection.rtl,
                validator: (value) => value?.isEmpty ?? true ? 'الرجاء إدخال الرمز البريدي' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isLoading ? null : _createOrder,
                child: _isLoading ? const CircularProgressIndicator() : const Text('تأكيد الطلب'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}