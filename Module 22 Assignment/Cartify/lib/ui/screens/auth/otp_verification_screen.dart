import 'dart:async';

import 'package:cartify/app/app_colors.dart';
import 'package:cartify/providers/auth_provider.dart';
import 'package:cartify/providers/cart_provider.dart';
import 'package:cartify/providers/wishlist_provider.dart';
import 'package:cartify/ui/screens/auth/login_screen.dart';
import 'package:cartify/ui/widgets/cartify_logo.dart';
import 'package:cartify/ui/widgets/feedback_helper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key, required this.email});

  final String email;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController();
  Timer? _timer;
  int _secondsRemaining = 60;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsRemaining = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining <= 1) {
        timer.cancel();
        if (mounted) setState(() => _secondsRemaining = 0);
      } else if (mounted) {
        setState(() => _secondsRemaining--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final cart = context.read<CartProvider>();
    final wish = context.read<WishListProvider>();

    final success = await auth.verifyOtp(
      email: widget.email,
      otp: _otpController.text.trim(),
    );
    if (!mounted) return;

    if (success) {
      showCartifySnackBar(context, 'Email verified successfully!');
      if (auth.isLoggedIn) {
        await Future.wait([cart.loadCart(), wish.loadWishlist()]);
        if (mounted) Navigator.of(context).pop(true);
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
        );
      }
    } else {
      showCartifySnackBar(
        context,
        auth.errorMessage ?? 'Invalid OTP code',
        isError: true,
      );
    }
  }

  Future<void> _resend() async {
    final auth = context.read<AuthProvider>();
    final ok = await auth.resendOtp(widget.email);
    if (!mounted) return;
    if (ok) {
      showCartifySnackBar(context, 'OTP resent to ${widget.email}');
      _startTimer();
    } else {
      showCartifySnackBar(
        context,
        auth.errorMessage ?? 'Could not resend OTP',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('OTP Verification')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                const CartifyLogo(centered: true, iconSize: 38, fontSize: 24),
                const SizedBox(height: 24),
                const Text(
                  'Enter OTP Code',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'A verification code has been sent to ${widget.email}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 6,
                  ),
                  decoration: const InputDecoration(hintText: 'Enter OTP'),
                  validator: (v) => (v == null || v.trim().length < 4)
                      ? 'Enter the OTP code'
                      : null,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: isLoading ? null : _verify,
                  child: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Verify'),
                ),
                const SizedBox(height: 16),
                Center(
                  child: _secondsRemaining > 0
                      ? Text(
                          'Resend code in ${_secondsRemaining}s',
                          style: const TextStyle(color: AppColors.textSecondary),
                        )
                      : TextButton(
                          onPressed: _resend,
                          child: const Text('Resend Code'),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
