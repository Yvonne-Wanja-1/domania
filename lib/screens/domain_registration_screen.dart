import 'package:flutter/material.dart';
import '../services/domain_service.dart';
import 'payment_screen.dart';

class DomainRegistrationScreen extends StatefulWidget {
  final String domain;

  const DomainRegistrationScreen({super.key, required this.domain});

  @override
  State<DomainRegistrationScreen> createState() =>
      _DomainRegistrationScreenState();
}

class _DomainRegistrationScreenState extends State<DomainRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  String _selectedRegistrar = 'Truehost';
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _isLoading = false;

  final List<String> _registrars = ['Truehost', 'Safaricom', 'HostPinnacle'];

  Future<void> _registerDomain() async {
    if (!_formKey.currentState!.validate()) return;

    // Navigate to payment screen
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentScreen(
          domain: widget.domain,
          amount: 1299.00, // Example price in KES
          onPaymentSuccess: (String transactionId) async {
            // Process domain registration after successful payment
            try {
              final domainService = DomainService();
              await domainService.registerDomain(
                domain: widget.domain,
                registrar: _selectedRegistrar,
                contactInfo: {
                  'name': _nameController.text,
                  'email': _emailController.text,
                  'phone': _phoneController.text,
                  'transactionId': transactionId,
                },
              );

              if (mounted) {
                // Pop payment screen
                Navigator.pop(context);
                // Pop registration screen
                Navigator.pop(context);
                // Show success message
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Domain registration successful!'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            } catch (e) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error registering domain: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }
          },
        ),
      ),
    );

    // If payment was cancelled
    if (result == null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment cancelled'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register Domain')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Register ${widget.domain}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: _selectedRegistrar,
                decoration: const InputDecoration(
                  labelText: 'Select Registrar',
                  border: OutlineInputBorder(),
                ),
                items: _registrars
                    .map(
                      (reg) => DropdownMenuItem(value: reg, child: Text(reg)),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedRegistrar = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Please enter your name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Please enter your email';
                  }
                  if (!value!.contains('@')) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Please enter your phone number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _registerDomain,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Register Domain'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
}
