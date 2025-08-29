import 'package:flutter/material.dart';
import 'package:mpesa_flutter_plugin/mpesa_flutter_plugin.dart';
import 'package:flutter_stripe/flutter_stripe.dart' hide Card;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class PaymentScreen extends StatefulWidget {
  final String domain;
  final double amount;
  final Function(String transactionId) onPaymentSuccess;

  const PaymentScreen({
    super.key,
    required this.domain,
    required this.amount,
    required this.onPaymentSuccess,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _selectedPaymentMethod = 'mpesa';
  final _phoneController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Initialize Stripe
    Stripe.publishableKey = dotenv.env['STRIPE_PUBLISHABLE_KEY'] ?? '';
  }

  Future<void> _initiateMpesaPayment() async {
    if (_phoneController.text.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter your phone number';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await MpesaFlutterPlugin.initializeMpesaSTKPush(
        businessShortCode: dotenv.env['MPESA_SHORT_CODE'] ?? '',
        transactionType: TransactionType.CustomerPayBillOnline,
        amount: widget.amount.toDouble(),
        partyA: _phoneController.text,
        partyB: dotenv.env['MPESA_SHORT_CODE'] ?? '',
        callBackURL: Uri.parse('https://your-callback-url.com/mpesa'),
        accountReference: widget.domain,
        phoneNumber: _phoneController.text,
        baseUri: Uri.parse(dotenv.env['MPESA_API_URL'] ?? ''),
        transactionDesc: 'Domain Registration: ${widget.domain}',
        passKey: dotenv.env['MPESA_PASSKEY'] ?? '',
      );

      if (response.isEmpty) {
        throw Exception('Failed to initiate payment');
      }

      // Handle successful initiation
      _showSuccessMessage('M-Pesa payment initiated. Please check your phone.');

      // In a real app, you'd listen for the callback to confirm payment
      // For demo, we'll simulate success after 5 seconds
      await Future.delayed(const Duration(seconds: 5));
      widget.onPaymentSuccess('MPESA-${DateTime.now().millisecondsSinceEpoch}');
    } catch (e) {
      setState(() {
        _errorMessage = 'Payment failed: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _initiateCardPayment() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Create payment intent on your server
      // For demo, we'll simulate success
      await Future.delayed(const Duration(seconds: 2));
      widget.onPaymentSuccess('CARD-${DateTime.now().millisecondsSinceEpoch}');
    } catch (e) {
      setState(() {
        _errorMessage = 'Payment failed: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showSuccessMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment'),
        elevation: 0,
        backgroundColor: colorScheme.surface,
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {
            // Show a bottom sheet with additional options
            showModalBottomSheet(
              context: context,
              builder: (context) => Container(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: Icon(Icons.payment, color: colorScheme.primary),
                      title: const Text('Make Payment'),
                      subtitle: const Text('Pay for domain registration'),
                      onTap: () {
                        Navigator.pop(context);
                        if (_selectedPaymentMethod == 'mpesa') {
                          _initiateMpesaPayment();
                        } else {
                          _initiateCardPayment();
                        }
                      },
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.history),
                      title: const Text('Payment History'),
                      onTap: () {
                        Navigator.pop(context);
                        // TODO: Navigate to payment history
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.help_outline),
                      title: const Text('Payment Help'),
                      onTap: () {
                        Navigator.pop(context);
                        // TODO: Show payment help dialog
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.contact_support),
                      title: const Text('Contact Support'),
                      onTap: () {
                        Navigator.pop(context);
                        // TODO: Show contact support options
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Order Summary Card
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        colorScheme.primary.withOpacity(0.05),
                        colorScheme.surface,
                      ],
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.receipt_long,
                              color: colorScheme.primary,
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Order Summary',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colorScheme.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: colorScheme.outline.withOpacity(0.1),
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Domain',
                                    style: TextStyle(
                                      color: colorScheme.onSurface
                                          .withOpacity(0.7),
                                    ),
                                  ),
                                  Text(
                                    widget.domain,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Amount',
                                    style: TextStyle(
                                      color: colorScheme.onSurface
                                          .withOpacity(0.7),
                                    ),
                                  ),
                                  Text(
                                    'KES ${widget.amount.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Payment Method Selection
              Text(
                'Select Payment Method',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _PaymentMethodCard(
                      isSelected: _selectedPaymentMethod == 'mpesa',
                      title: 'M-Pesa',
                      subtitle: 'Pay with M-Pesa',
                      icon: Icons.mobile_friendly,
                      onTap: () => setState(() {
                        _selectedPaymentMethod = 'mpesa';
                      }),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _PaymentMethodCard(
                      isSelected: _selectedPaymentMethod == 'card',
                      title: 'Card',
                      subtitle: 'Pay with card',
                      icon: Icons.credit_card,
                      onTap: () => setState(() {
                        _selectedPaymentMethod = 'card';
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Payment Form
              if (_selectedPaymentMethod == 'mpesa') ...[
                TextField(
                  controller: _phoneController,
                  decoration: InputDecoration(
                    labelText: 'M-Pesa Phone Number',
                    hintText: '254XXXXXXXXX',
                    prefixIcon: const Icon(Icons.phone),
                  ),
                  keyboardType: TextInputType.phone,
                ),
              ],

              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Text(
                  _errorMessage!,
                  style: TextStyle(color: colorScheme.error),
                ),
              ],

              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading
                    ? null
                    : () {
                        if (_selectedPaymentMethod == 'mpesa') {
                          _initiateMpesaPayment();
                        } else {
                          _initiateCardPayment();
                        }
                      },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        'Pay ${widget.amount.toStringAsFixed(2)} KES',
                        style: const TextStyle(fontSize: 16),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }
}

class _PaymentMethodCard extends StatelessWidget {
  final bool isSelected;
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _PaymentMethodCard({
    required this.isSelected,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          decoration: BoxDecoration(
            color: isSelected
                ? colorScheme.primaryContainer.withOpacity(0.2)
                : null,
            border: Border.all(
              color: isSelected
                  ? colorScheme.primary.withOpacity(0.3)
                  : colorScheme.outline.withOpacity(0.2),
              width: 1,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 28,
                color: isSelected
                    ? colorScheme.primary
                    : colorScheme.onSurface.withOpacity(0.7),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? colorScheme.primary : null,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
