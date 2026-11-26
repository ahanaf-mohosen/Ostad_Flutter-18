import 'package:cartify/app/app_colors.dart';
import 'package:cartify/providers/cart_provider.dart';
import 'package:cartify/providers/navigation_provider.dart';
import 'package:cartify/ui/widgets/feedback_helper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Payment method & simulated SSLCommerz/Invoice OTP verification flow
/// aligned with the Video 2 checkout reference.
class PaymentGatewayScreen extends StatefulWidget {
  const PaymentGatewayScreen({
    super.key,
    required this.invoiceId,
    required this.amount,
  });

  final String invoiceId;
  final double amount;

  @override
  State<PaymentGatewayScreen> createState() => _PaymentGatewayScreenState();
}

class _PaymentGatewayScreenState extends State<PaymentGatewayScreen> {
  String _selectedMethod = 'Mobile Banking (bKash / Nagad)';
  bool _showOtpStep = false;
  final _otpController = TextEditingController();

  static const _methods = [
    ('Mobile Banking (bKash / Nagad)', Icons.phone_android_rounded),
    ('Cards (Visa / Mastercard)', Icons.credit_card_rounded),
    ('Net Banking', Icons.account_balance_rounded),
    ('Cash on Delivery', Icons.local_shipping_outlined),
  ];

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _completePayment({required bool isSuccess}) async {
    if (!isSuccess) {
      showCartifySnackBar(
        context,
        'Payment failed or cancelled for ${widget.invoiceId}.',
        isError: true,
      );
      return;
    }

    final cart = context.read<CartProvider>();
    final nav = context.read<NavigationProvider>();
    for (final item in List.of(cart.items)) {
      await cart.removeItem(item.id);
    }
    cart.clearLocalCart();
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        icon: const Icon(
          Icons.check_circle_rounded,
          color: AppColors.success,
          size: 52,
        ),
        title: const Text('Order Confirmed!'),
        content: Text(
          'Invoice: ${widget.invoiceId}\nPaid: ৳${widget.amount.toStringAsFixed(0)}\nMethod: $_selectedMethod',
          textAlign: TextAlign.center,
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              nav.goHome();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            child: const Text('Back to Home'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment Method')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _showOtpStep ? _buildInvoiceOtpView() : _buildMethodPicker(),
      ),
    );
  }

  Widget _buildMethodPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Invoice ID',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  Text(
                    widget.invoiceId,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              Text(
                '৳${widget.amount.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Select Payment Gateway',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        ..._methods.map((entry) {
          final (title, icon) = entry;
          final selected = _selectedMethod == title;
          return Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: selected ? AppColors.primary : AppColors.cardBorder,
                width: selected ? 1.6 : 1,
              ),
            ),
            child: ListTile(
              onTap: () => setState(() => _selectedMethod = title),
              leading: Icon(icon, color: AppColors.primary),
              title: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              trailing: Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: selected ? AppColors.primary : AppColors.textMuted,
              ),
            ),
          );
        }),
        const Spacer(),
        ElevatedButton(
          onPressed: () {
            if (_selectedMethod == 'Cash on Delivery') {
              _completePayment(isSuccess: true);
            } else {
              setState(() => _showOtpStep = true);
            }
          },
          child: const Text('Pay Now'),
        ),
      ],
    );
  }

  Widget _buildInvoiceOtpView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            children: [
              const Icon(Icons.verified_user_outlined,
                  size: 44, color: AppColors.primary),
              const SizedBox(height: 10),
              Text(
                'Gateway Verification • $_selectedMethod',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Invoice: ${widget.invoiceId}  |  Amount: ৳${widget.amount.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _otpController,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                decoration: const InputDecoration(
                  hintText: 'Enter Demo Payment OTP (e.g. 1234)',
                  fillColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  side: const BorderSide(color: AppColors.danger),
                  minimumSize: const Size(0, 48),
                ),
                onPressed: () => _completePayment(isSuccess: false),
                child: const Text('Fail'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () => _completePayment(isSuccess: true),
                child: const Text('Success'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
