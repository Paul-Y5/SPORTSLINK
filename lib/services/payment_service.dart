/// Stripe Payment Service for SPORTSLINK
///
/// Handles payment processing for field reservations using Stripe.
///
/// Usage:
/// 1. Create payment intent via backend
/// 2. Present Stripe payment sheet
/// 3. Handle result
///
/// Dependencies:
/// - flutter_stripe: ^10.0.0
/// - Add to pubspec.yaml

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:sports_link/config.dart';
// import 'package:flutter_stripe/flutter_stripe.dart';

/// Payment service for Stripe integration
class PaymentService {
  /// Base URL for the backend API
  static const String baseUrl = apiBaseUrl;

  /// Stripe publishable key (get from backend or environment)
  static const String stripePublishableKey = 'pk_test_YOUR_KEY_HERE';

  /// JWT token for authenticated requests
  String? _authToken;

  /// Singleton instance
  static final PaymentService _instance = PaymentService._internal();
  factory PaymentService() => _instance;
  PaymentService._internal();

  /// Set authentication token
  void setAuthToken(String token) {
    _authToken = token;
  }

  /// Initialize Stripe
  /// Call this in main() before runApp()
  static Future<void> initialize() async {
    // Uncomment when adding flutter_stripe:
    // Stripe.publishableKey = stripePublishableKey;
    // await Stripe.instance.applySettings();
  }

  /// Create a payment intent for a reservation
  ///
  /// Returns the client secret for the Stripe payment sheet
  Future<PaymentIntentResult> createPaymentIntent({
    required int reservaId,
    double? amount,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/payments/create-intent'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_authToken',
      },
      body: jsonEncode({
        'reserva_id': reservaId,
        if (amount != null) 'amount': amount,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return PaymentIntentResult(
        paymentId: data['id'],
        clientSecret: data['client_secret'],
        amount: data['amount'],
        currency: data['currency'],
        status: data['status'],
      );
    } else {
      final error = jsonDecode(response.body);
      throw PaymentException(error['detail'] ?? 'Failed to create payment');
    }
  }

  /// Present the Stripe payment sheet
  ///
  /// Call after creating payment intent
  Future<bool> presentPaymentSheet(String clientSecret) async {
    // Uncomment when adding flutter_stripe:
    // try {
    //   await Stripe.instance.initPaymentSheet(
    //     paymentSheetParameters: SetupPaymentSheetParameters(
    //       paymentIntentClientSecret: clientSecret,
    //       merchantDisplayName: 'SPORTSLINK',
    //       style: ThemeMode.system,
    //     ),
    //   );
    //
    //   await Stripe.instance.presentPaymentSheet();
    //   return true;
    // } on StripeException catch (e) {
    //   throw PaymentException(e.error.localizedMessage ?? 'Payment failed');
    // }

    // Placeholder for testing (remove when Stripe is configured)
    throw PaymentException('Stripe not configured. Add flutter_stripe package.');
  }

  /// Get payment status
  Future<PaymentStatus> getPaymentStatus(int paymentId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/payments/$paymentId'),
      headers: {
        'Authorization': 'Bearer $_authToken',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return PaymentStatus.fromJson(data);
    } else {
      throw PaymentException('Failed to get payment status');
    }
  }

  /// Request a refund
  Future<void> requestRefund(int paymentId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/payments/$paymentId/refund'),
      headers: {
        'Authorization': 'Bearer $_authToken',
      },
    );

    if (response.statusCode != 200) {
      final error = jsonDecode(response.body);
      throw PaymentException(error['detail'] ?? 'Refund failed');
    }
  }

  /// Complete payment flow
  ///
  /// Convenience method that creates intent and presents sheet
  Future<PaymentResult> payForReservation(int reservaId) async {
    try {
      // 1. Create payment intent
      final intent = await createPaymentIntent(reservaId: reservaId);

      // 2. Present payment sheet
      final success = await presentPaymentSheet(intent.clientSecret);

      if (success) {
        return PaymentResult(
          success: true,
          paymentId: intent.paymentId,
          message: 'Payment successful',
        );
      } else {
        return PaymentResult(
          success: false,
          message: 'Payment cancelled',
        );
      }
    } on PaymentException catch (e) {
      return PaymentResult(
        success: false,
        message: e.message,
      );
    }
  }
}

/// Result of creating a payment intent
class PaymentIntentResult {
  final int paymentId;
  final String clientSecret;
  final int amount;
  final String currency;
  final String status;

  PaymentIntentResult({
    required this.paymentId,
    required this.clientSecret,
    required this.amount,
    required this.currency,
    required this.status,
  });

  /// Amount in decimal (e.g., 25.00 EUR)
  double get amountDecimal => amount / 100;
}

/// Payment status from backend
class PaymentStatus {
  final int id;
  final int reservaId;
  final int amount;
  final String currency;
  final String status;
  final DateTime createdAt;
  final DateTime? paidAt;

  PaymentStatus({
    required this.id,
    required this.reservaId,
    required this.amount,
    required this.currency,
    required this.status,
    required this.createdAt,
    this.paidAt,
  });

  factory PaymentStatus.fromJson(Map<String, dynamic> json) {
    return PaymentStatus(
      id: json['id'],
      reservaId: json['reserva_id'],
      amount: json['amount'],
      currency: json['currency'],
      status: json['status'],
      createdAt: DateTime.parse(json['created_at']),
      paidAt: json['paid_at'] != null ? DateTime.parse(json['paid_at']) : null,
    );
  }

  bool get isPending => status == 'pending';
  bool get isSucceeded => status == 'succeeded';
  bool get isFailed => status == 'failed';
  bool get isRefunded => status == 'refunded';
}

/// Result of a payment attempt
class PaymentResult {
  final bool success;
  final int? paymentId;
  final String message;

  PaymentResult({
    required this.success,
    this.paymentId,
    required this.message,
  });
}

/// Payment exception
class PaymentException implements Exception {
  final String message;
  PaymentException(this.message);

  @override
  String toString() => 'PaymentException: $message';
}
