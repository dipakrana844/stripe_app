import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../presentation/bloc/payment_bloc.dart';
import '../../presentation/bloc/payment_event.dart';
import '../../presentation/bloc/payment_state.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  String _selectedCurrency = AppConstants.supportedCurrencies.first;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _submitPayment(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      final double amount = double.parse(_amountController.text);
      context.read<PaymentBloc>().add(
        ExecuteStripePaymentEvent(amount: amount, currency: _selectedCurrency),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Stripe Checkout',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded),
            tooltip: 'Payment History',
            onPressed: () {
              context.push('/payment-history');
            },
          ),
        ],
      ),
      body: BlocListener<PaymentBloc, PaymentState>(
        listener: (context, state) {
          if (state.status == PaymentStateStatus.success) {
            _showResultDialog(
              context: context,
              title: 'Payment Successful',
              message:
                  state.message ??
                  'Thank you! Your payment has been processed successfully.',
              isSuccess: true,
            );
          } else if (state.status == PaymentStateStatus.failure) {
            _showResultDialog(
              context: context,
              title: 'Payment Failed',
              message:
                  state.message ??
                  'An error occurred during transaction processing.',
              isSuccess: false,
            );
          } else if (state.status == PaymentStateStatus.cancelled) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message ?? 'Payment cancelled by user.'),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Brand / Illustration Area
                    const Icon(
                      Icons.payment_rounded,
                      size: 80,
                      color: Color(0xFF6200EE),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Pay Securely with Stripe',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Enter payment amount and select currency to checkout.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Inputs Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Payment Details',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Amount Field
                            TextFormField(
                              controller: _amountController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: const InputDecoration(
                                labelText: 'Amount',
                                prefixIcon: Icon(Icons.attach_money),
                                hintText: '0.00',
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter an amount';
                                }
                                final parsed = double.tryParse(value);
                                if (parsed == null || parsed <= 0) {
                                  return 'Enter a valid positive number';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // Currency Dropdown
                            DropdownButtonFormField<String>(
                              initialValue: _selectedCurrency,
                              decoration: const InputDecoration(
                                labelText: 'Currency',
                                prefixIcon: Icon(Icons.monetization_on),
                              ),
                              items: AppConstants.supportedCurrencies.map((
                                String value,
                              ) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),
                              onChanged: (newValue) {
                                if (newValue != null) {
                                  setState(() {
                                    _selectedCurrency = newValue;
                                  });
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Payment Status / Loading Cards
                    BlocBuilder<PaymentBloc, PaymentState>(
                      builder: (context, state) {
                        if (state.status == PaymentStateStatus.loadingIntent ||
                            state.status == PaymentStateStatus.loadingSheet) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 24.0),
                            child: Card(
                              color: theme.colorScheme.primary.withAlpha(20),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Row(
                                  children: [
                                    const CircularProgressIndicator.adaptive(),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Text(
                                        state.status ==
                                                PaymentStateStatus.loadingIntent
                                            ? 'Generating Payment Intent...'
                                            : 'Launching Payment Gateway...',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: theme.colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }

                        if (state.paymentIntentId != null &&
                            (state.status == PaymentStateStatus.success ||
                                state.status == PaymentStateStatus.failure)) {
                          final isSuccess =
                              state.status == PaymentStateStatus.success;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 24.0),
                            child: Card(
                              color: isSuccess
                                  ? Colors.green.shade50
                                  : Colors.red.shade50,
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isSuccess
                                          ? 'Transaction Success'
                                          : 'Transaction Failed',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: isSuccess
                                            ? Colors.green.shade800
                                            : Colors.red.shade800,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'ID: ${state.paymentIntentId}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontFamily: 'monospace',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }

                        return const SizedBox.shrink();
                      },
                    ),

                    // Pay Button
                    BlocBuilder<PaymentBloc, PaymentState>(
                      builder: (context, state) {
                        final isLoading =
                            state.status == PaymentStateStatus.loadingIntent ||
                            state.status == PaymentStateStatus.loadingSheet;

                        return ElevatedButton(
                          onPressed: isLoading
                              ? null
                              : () => _submitPayment(context),
                          child: isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : const Text('PROCEED TO PAYMENT'),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showResultDialog({
    required BuildContext context,
    required String title,
    required String message,
    required bool isSuccess,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          icon: Icon(
            isSuccess
                ? Icons.check_circle_outline_rounded
                : Icons.error_outline_rounded,
            size: 60,
            color: isSuccess ? Colors.green : Colors.red,
          ),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(message, textAlign: TextAlign.center),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                context.read<PaymentBloc>().add(
                  const ResetPaymentStatusEvent(),
                );
              },
              child: const Text('DISMISS'),
            ),
          ],
        );
      },
    );
  }
}
