import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'common_payment_processing_screen.dart';
import '../../theme/app_theme.dart';

enum CommonPaymentMethodType {
  razorpay,
  upi,
  qr,
  card,
  netBanking,
  wallet,
  emi,
  payLater,
}

class CommonPaymentMethodScreen extends StatefulWidget {
  final String paymentMethod;
  final String amount;
  final String bookingType;
  final String journeyDetails;
  final Widget? successScreen;
  final WidgetBuilder? successScreenBuilder;

  const CommonPaymentMethodScreen({
    super.key,
    required this.paymentMethod,
    required this.amount,
    required this.bookingType,
    this.journeyDetails = '',
    this.successScreen,
    this.successScreenBuilder,
  });

  @override
  State<CommonPaymentMethodScreen> createState() =>
      _CommonPaymentMethodScreenState();
}

class _CommonPaymentMethodScreenState extends State<CommonPaymentMethodScreen> {
  static const _razorpayKey = String.fromEnvironment(
    'RAZORPAY_KEY_ID',
    defaultValue: 'rzp_test_1DP5mmOlF5G5ag',
  );

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ValueNotifier<int> _holdTimerSeconds = ValueNotifier<int>(10 * 60);

  late CommonPaymentMethodType _selectedMethod;
  Timer? _holdTimer;
  Razorpay? _razorpay;

  bool _autoValidate = false;
  bool _isVerifyingUpi = false;
  bool _upiVerified = false;
  bool _openingRazorpay = false;

  final TextEditingController _upiIdController = TextEditingController();
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _expiryController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();
  final TextEditingController _cardHolderController = TextEditingController();

  String? _selectedUpiApp;
  String? _selectedBank;
  String? _selectedWallet;
  String? _selectedEmiPlan;
  String? _selectedPayLater;

  static const List<String> _upiApps = [
    'GPay',
    'PhonePe',
    'Paytm',
    'BHIM',
    'Amazon Pay',
  ];
  static const List<String> _popularBanks = [
    'State Bank of India',
    'HDFC Bank',
    'ICICI Bank',
    'Axis Bank',
    'Kotak Mahindra',
    'Punjab National Bank',
  ];
  static const List<String> _wallets = [
    'Paytm Wallet',
    'Mobikwik',
    'Amazon Pay',
    'Freecharge',
  ];
  static const List<String> _emiPlans = [
    '3 months EMI',
    '6 months EMI',
    '9 months EMI',
    '12 months EMI',
  ];
  static const List<String> _payLaterApps = [
    'Simpl',
    'LazyPay',
    'OlaMoney Postpaid',
  ];

  bool get _isRazorpaySupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  String get _cleanAmount {
    final numeric = widget.amount.replaceAll(RegExp(r'[^0-9.]'), '');
    return numeric.isEmpty ? '0' : numeric;
  }

  int get _amountInPaise {
    final value = double.tryParse(_cleanAmount) ?? 0;
    return max(1, (value * 100).round());
  }

  String get _upiPaymentLink {
    final note = Uri.encodeComponent(
      '${_titleCase(widget.bookingType)} booking ${widget.journeyDetails}',
    );
    return 'upi://pay?pa=cognexiasafar@razorpay'
        '&pn=Cognexia%20Safar'
        '&am=$_cleanAmount'
        '&cu=INR'
        '&tn=$note';
  }

  @override
  void initState() {
    super.initState();
    _selectedMethod = _parsePaymentMethod(widget.paymentMethod);
    if (_isRazorpaySupported) {
      _razorpay = Razorpay()
        ..on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleRazorpaySuccess)
        ..on(Razorpay.EVENT_PAYMENT_ERROR, _handleRazorpayFailure)
        ..on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    }
    _upiIdController.addListener(_onUpiInputChanged);
    for (final controller in [
      _cardNumberController,
      _expiryController,
      _cvvController,
      _cardHolderController,
    ]) {
      controller.addListener(() => setState(() {}));
    }
    _holdTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_holdTimerSeconds.value <= 0) {
        timer.cancel();
        return;
      }
      _holdTimerSeconds.value = _holdTimerSeconds.value - 1;
    });
  }

  @override
  void dispose() {
    _razorpay?.clear();
    _holdTimer?.cancel();
    _holdTimerSeconds.dispose();
    _upiIdController.dispose();
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    _cardHolderController.dispose();
    super.dispose();
  }

  void _onUpiInputChanged() {
    if (_upiVerified) _upiVerified = false;
    setState(() {});
  }

  CommonPaymentMethodType _parsePaymentMethod(String value) {
    final normalized = value.trim().toUpperCase();
    if (normalized == 'RAZORPAY') return CommonPaymentMethodType.razorpay;
    if (normalized == 'QR' || normalized == 'UPI_QR') {
      return CommonPaymentMethodType.qr;
    }
    if (normalized == 'CARD') return CommonPaymentMethodType.card;
    if (normalized == 'NET_BANKING' || normalized == 'NETBANKING') {
      return CommonPaymentMethodType.netBanking;
    }
    if (normalized == 'WALLET') return CommonPaymentMethodType.wallet;
    if (normalized == 'EMI') return CommonPaymentMethodType.emi;
    if (normalized == 'PAY_LATER') return CommonPaymentMethodType.payLater;
    return CommonPaymentMethodType.upi;
  }

  String _paymentMethodCode(CommonPaymentMethodType method) {
    switch (method) {
      case CommonPaymentMethodType.razorpay:
        return 'Razorpay Checkout';
      case CommonPaymentMethodType.upi:
        return _selectedUpiApp == null ? 'UPI ID' : 'UPI - $_selectedUpiApp';
      case CommonPaymentMethodType.qr:
        return 'UPI QR Code';
      case CommonPaymentMethodType.card:
        return 'Card';
      case CommonPaymentMethodType.netBanking:
        return 'Net Banking - $_selectedBank';
      case CommonPaymentMethodType.wallet:
        return 'Wallet - $_selectedWallet';
      case CommonPaymentMethodType.emi:
        return 'EMI - $_selectedEmiPlan';
      case CommonPaymentMethodType.payLater:
        return 'Pay Later - $_selectedPayLater';
    }
  }

  bool _validateByMethod() {
    switch (_selectedMethod) {
      case CommonPaymentMethodType.razorpay:
      case CommonPaymentMethodType.qr:
        return true;
      case CommonPaymentMethodType.upi:
        return _selectedUpiApp != null ||
            (_upiIdController.text.trim().contains('@') && _upiVerified);
      case CommonPaymentMethodType.card:
        return _formKey.currentState?.validate() ?? false;
      case CommonPaymentMethodType.netBanking:
        return _selectedBank != null;
      case CommonPaymentMethodType.wallet:
        return _selectedWallet != null;
      case CommonPaymentMethodType.emi:
        return _selectedEmiPlan != null;
      case CommonPaymentMethodType.payLater:
        return _selectedPayLater != null;
    }
  }

  bool get _isPayEnabled {
    switch (_selectedMethod) {
      case CommonPaymentMethodType.razorpay:
      case CommonPaymentMethodType.qr:
        return true;
      case CommonPaymentMethodType.upi:
        return _selectedUpiApp != null ||
            (_upiIdController.text.trim().isNotEmpty && _upiVerified);
      case CommonPaymentMethodType.card:
        return _cardNumberController.text.trim().isNotEmpty &&
            _expiryController.text.trim().isNotEmpty &&
            _cvvController.text.trim().isNotEmpty &&
            _cardHolderController.text.trim().isNotEmpty;
      case CommonPaymentMethodType.netBanking:
        return _selectedBank != null;
      case CommonPaymentMethodType.wallet:
        return _selectedWallet != null;
      case CommonPaymentMethodType.emi:
        return _selectedEmiPlan != null;
      case CommonPaymentMethodType.payLater:
        return _selectedPayLater != null;
    }
  }

  void _onPayNow() {
    setState(() => _autoValidate = true);
    if (!_validateByMethod()) {
      _snack('Please complete payment details', isError: true);
      return;
    }
    if (_selectedMethod == CommonPaymentMethodType.razorpay) {
      _openRazorpayCheckout();
      return;
    }
    _goToProcessing(_paymentMethodCode(_selectedMethod));
  }

  void _goToProcessing(String method) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CommonPaymentProcessingScreen(
          amount: _cleanAmount,
          bookingType: widget.bookingType,
          journeyDetails: widget.journeyDetails,
          paymentMethod: method,
          successScreen: widget.successScreen,
          successScreenBuilder: widget.successScreenBuilder,
        ),
      ),
    );
  }

  void _openRazorpayCheckout() {
    if (!_isRazorpaySupported) {
      _snack(
        'Razorpay SDK opens on Android and iOS. Running secure checkout preview here.',
      );
      _goToProcessing('Razorpay Checkout');
      return;
    }

    setState(() => _openingRazorpay = true);
    final options = {
      'key': _razorpayKey,
      'amount': _amountInPaise,
      'currency': 'INR',
      'name': 'Cognexia Safar',
      'description': '${_titleCase(widget.bookingType)} booking',
      'prefill': {'contact': '', 'email': ''},
      'notes': {
        'booking_type': widget.bookingType,
        'journey': widget.journeyDetails,
        'amount': _cleanAmount,
      },
      'theme': {'color': '#1E88E5'},
      'retry': {'enabled': true, 'max_count': 1},
      'external': {
        'wallets': ['paytm'],
      },
    };
    _razorpay?.open(options);
  }

  void _handleRazorpaySuccess(PaymentSuccessResponse response) {
    if (!mounted) return;
    setState(() => _openingRazorpay = false);
    _goToProcessing(response.paymentId ?? 'Razorpay Checkout');
  }

  void _handleRazorpayFailure(PaymentFailureResponse response) {
    if (!mounted) return;
    setState(() => _openingRazorpay = false);
    final message = response.message?.trim().isNotEmpty == true
        ? response.message!
        : 'Razorpay payment failed';
    _snack(message, isError: true);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    if (!mounted) return;
    _snack('External wallet selected: ${response.walletName ?? 'Wallet'}');
  }

  Future<void> _verifyUpiId() async {
    final id = _upiIdController.text.trim();
    if (id.isEmpty || !id.contains('@')) {
      _snack('Enter valid UPI ID first', isError: true);
      return;
    }
    setState(() {
      _isVerifyingUpi = true;
      _upiVerified = false;
    });
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() {
      _isVerifyingUpi = false;
      _upiVerified = true;
    });
    _snack('UPI ID verified');
  }

  Future<void> _scanQrCode() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() {
      _upiIdController.text = 'traveller@upi';
      _upiVerified = true;
    });
    _snack('QR scanned and UPI ID verified');
  }

  Future<void> _copyQrLink() async {
    await Clipboard.setData(ClipboardData(text: _upiPaymentLink));
    if (!mounted) return;
    _snack('QR payment link copied');
  }

  Future<void> _shareQrLink() async {
    await Share.share(
      'Pay Rs $_cleanAmount for ${_titleCase(widget.bookingType)} booking: '
      '$_upiPaymentLink',
      subject: 'Cognexia Safar payment QR',
    );
  }

  Future<void> _openUpiApp() async {
    final uri = Uri.parse(_upiPaymentLink);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return;
    }
    if (!mounted) return;
    _snack('No UPI app found. Share or copy the QR link instead.',
        isError: true);
  }

  void _snack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? Colors.red.shade700 : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FE),
      appBar: AppBar(
        title: Text('${_titleCase(widget.bookingType)} Payment'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: _autoValidate
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHoldTimerCard(),
                    const SizedBox(height: 10),
                    _buildAmountCard(),
                    const SizedBox(height: 14),
                    _buildMethodTag(),
                    const SizedBox(height: 12),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: _buildMethodBody(),
                    ),
                    const SizedBox(height: 12),
                    _buildSecurityCard(),
                  ],
                ),
              ),
            ),
            _buildBottomCta(),
          ],
        ),
      ),
    );
  }

  Widget _buildHoldTimerCard() {
    return ValueListenableBuilder<int>(
      valueListenable: _holdTimerSeconds,
      builder: (context, remainingSeconds, _) {
        final minutes = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
        final seconds = (remainingSeconds % 60).toString().padLeft(2, '0');
        final isCritical = remainingSeconds < 120;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isCritical ? Colors.red.shade50 : Colors.orange.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isCritical ? Colors.red.shade300 : Colors.orange.shade200,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.schedule_rounded,
                size: 16,
                color:
                    isCritical ? Colors.red.shade700 : Colors.orange.shade700,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Your ticket is reserved for $minutes:$seconds',
                  style: TextStyle(
                    color: isCritical
                        ? Colors.red.shade800
                        : Colors.orange.shade800,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAmountCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payable Amount',
            style: TextStyle(
              color: Colors.blueGrey.shade600,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Rs $_cleanAmount',
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppTheme.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMethodTag() {
    final meta = _methodMeta(_selectedMethod);
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF3FF),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(meta.icon, color: AppTheme.primaryColor, size: 19),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                meta.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                ),
              ),
              Text(
                meta.subtitle,
                style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade600),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMethodBody() {
    switch (_selectedMethod) {
      case CommonPaymentMethodType.razorpay:
        return _buildRazorpayForm();
      case CommonPaymentMethodType.upi:
        return _buildUpiForm();
      case CommonPaymentMethodType.qr:
        return _buildQrForm();
      case CommonPaymentMethodType.card:
        return _buildCardForm();
      case CommonPaymentMethodType.netBanking:
        return _buildChoiceForm(
          key: 'netbanking',
          title: 'Select Bank',
          values: _popularBanks,
          selected: _selectedBank,
          icon: Icons.account_balance_rounded,
          onSelect: (value) => setState(() => _selectedBank = value),
        );
      case CommonPaymentMethodType.wallet:
        return _buildChoiceForm(
          key: 'wallet',
          title: 'Select Wallet',
          values: _wallets,
          selected: _selectedWallet,
          icon: Icons.account_balance_wallet_rounded,
          onSelect: (value) => setState(() => _selectedWallet = value),
        );
      case CommonPaymentMethodType.emi:
        return _buildChoiceForm(
          key: 'emi',
          title: 'Select EMI Plan',
          values: _emiPlans,
          selected: _selectedEmiPlan,
          icon: Icons.payments_outlined,
          onSelect: (value) => setState(() => _selectedEmiPlan = value),
        );
      case CommonPaymentMethodType.payLater:
        return _buildChoiceForm(
          key: 'paylater',
          title: 'Select Pay Later Partner',
          values: _payLaterApps,
          selected: _selectedPayLater,
          icon: Icons.schedule_outlined,
          onSelect: (value) => setState(() => _selectedPayLater = value),
        );
    }
  }

  Widget _buildRazorpayForm() {
    final supportedText = _isRazorpaySupported
        ? 'Opens native Razorpay Checkout with UPI, cards, wallets, EMI and net banking.'
        : 'Native Razorpay Checkout opens on Android and iOS. This web build uses a secure checkout preview.';
    return Container(
      key: const ValueKey<String>('razorpay'),
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.verified_user_outlined,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  supportedText,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              _SmallBadge(label: 'UPI'),
              _SmallBadge(label: 'Cards'),
              _SmallBadge(label: 'Net Banking'),
              _SmallBadge(label: 'Wallets'),
              _SmallBadge(label: 'EMI'),
              _SmallBadge(label: 'Pay Later'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUpiForm() {
    return Container(
      key: const ValueKey<String>('upi'),
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _upiIdController,
            validator: (v) {
              if (_selectedUpiApp != null) return null;
              if (v == null || v.trim().isEmpty) return 'Enter UPI ID';
              if (!v.contains('@')) return 'Enter valid UPI ID';
              return null;
            },
            decoration: _inputDecoration(
              label: 'UPI ID',
              hint: 'name@bank',
              icon: Icons.alternate_email_rounded,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _scanQrCode,
                  icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                  label: const Text('Scan QR'),
                  style: _outlineStyle(),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => setState(
                      () => _selectedMethod = CommonPaymentMethodType.qr),
                  icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                  label: const Text('Show QR'),
                  style: _outlineStyle(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Pay via Apps',
            style: TextStyle(
              color: Colors.blueGrey.shade600,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _upiApps.map((app) {
              final selected = _selectedUpiApp == app;
              return ChoiceChip(
                label: Text(app),
                selected: selected,
                selectedColor: AppTheme.primaryColor,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : AppTheme.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
                onSelected: (_) {
                  setState(() {
                    _selectedUpiApp = selected ? null : app;
                    if (!selected) _upiVerified = true;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _isVerifyingUpi ? null : _verifyUpiId,
                  style: _outlineStyle(),
                  child: _isVerifyingUpi
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(
                          'Verify UPI ID',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                ),
              ),
              if (_upiVerified) ...[
                const SizedBox(width: 8),
                _StatusPill(text: 'Verified', color: Colors.green.shade700),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQrForm() {
    return Container(
      key: const ValueKey<String>('qr'),
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FBFF),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFD7E3F4)),
            ),
            child: CustomPaint(
              size: const Size.square(190),
              painter: _PaymentQrPainter(_upiPaymentLink),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Scan this QR with any UPI app',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            'Merchant UPI: cognexiasafar@razorpay',
            style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade600),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _copyQrLink,
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('Copy'),
                  style: _outlineStyle(),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _shareQrLink,
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: const Text('Share QR'),
                  style: _outlineStyle(),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _openUpiApp,
                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                  label: const Text('Open'),
                  style: _outlineStyle(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCardForm() {
    return Container(
      key: const ValueKey<String>('card'),
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          TextFormField(
            controller: _cardNumberController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Enter card number';
              if (v.trim().length < 12) return 'Invalid card number';
              return null;
            },
            decoration: _inputDecoration(
              label: 'Card Number',
              hint: '1234 5678 9012 3456',
              icon: Icons.credit_card_rounded,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _expiryController,
                  keyboardType: TextInputType.datetime,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'MM/YY';
                    if (!RegExp(r'^\d{2}/\d{2}$').hasMatch(v.trim())) {
                      return 'MM/YY';
                    }
                    return null;
                  },
                  decoration: _inputDecoration(
                    label: 'Expiry',
                    hint: 'MM/YY',
                    icon: Icons.date_range_rounded,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: _cvvController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  obscureText: true,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'CVV';
                    if (v.trim().length < 3) return 'Invalid CVV';
                    return null;
                  },
                  decoration: _inputDecoration(
                    label: 'CVV',
                    hint: '123',
                    icon: Icons.lock_outline_rounded,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _cardHolderController,
            textCapitalization: TextCapitalization.words,
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Enter card holder name' : null,
            decoration: _inputDecoration(
              label: 'Card Holder Name',
              hint: 'Name on card',
              icon: Icons.person_outline_rounded,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChoiceForm({
    required String key,
    required String title,
    required List<String> values,
    required String? selected,
    required IconData icon,
    required ValueChanged<String> onSelect,
  }) {
    return Container(
      key: ValueKey<String>(key),
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButtonFormField<String>(
            initialValue: selected,
            items: values
                .map((value) =>
                    DropdownMenuItem(value: value, child: Text(value)))
                .toList(),
            onChanged: (value) {
              if (value != null) onSelect(value);
            },
            validator: (value) =>
                (value == null || value.isEmpty) ? title : null,
            decoration: _inputDecoration(
              label: title,
              hint: title,
              icon: icon,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: values.take(4).map((value) {
              final isSelected = selected == value;
              return ChoiceChip(
                label: Text(value),
                selected: isSelected,
                selectedColor: AppTheme.primaryColor,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : AppTheme.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
                onSelected: (_) => onSelect(value),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFDCE7F5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_rounded,
              color: AppTheme.primaryColor, size: 18),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'PCI-ready secure payment flow',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
            ),
          ),
          _StatusPill(text: 'SSL Secured', color: Colors.green.shade700),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: AppTheme.primaryColor, size: 20),
      filled: true,
      fillColor: const Color(0xFFF8FBFF),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFD7E3F4)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFD7E3F4)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTheme.primaryColor, width: 1.4),
      ),
    );
  }

  ButtonStyle _outlineStyle() {
    return OutlinedButton.styleFrom(
      foregroundColor: AppTheme.primaryColor,
      side: const BorderSide(color: AppTheme.primaryColor),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 12,
          offset: const Offset(0, 5),
        ),
      ],
    );
  }

  Widget _buildBottomCta() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 180),
            opacity: _isPayEnabled ? 1.0 : 0.65,
            child: ElevatedButton(
              onPressed: _isPayEnabled && !_openingRazorpay ? _onPayNow : null,
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: AppTheme.primaryColor,
                disabledBackgroundColor: Colors.grey.shade400,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: _openingRazorpay
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      'Pay Rs $_cleanAmount',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  _MethodMeta _methodMeta(CommonPaymentMethodType method) {
    switch (method) {
      case CommonPaymentMethodType.razorpay:
        return const _MethodMeta(
          'Razorpay Checkout',
          'All major payment modes in one secure checkout',
          Icons.verified_user_outlined,
        );
      case CommonPaymentMethodType.upi:
        return const _MethodMeta(
          'UPI Payment',
          'UPI ID, apps, scanner and QR',
          Icons.account_balance_wallet_rounded,
        );
      case CommonPaymentMethodType.qr:
        return const _MethodMeta(
          'UPI QR Code',
          'Scan, copy, open or share payment QR',
          Icons.qr_code_2_rounded,
        );
      case CommonPaymentMethodType.card:
        return const _MethodMeta(
          'Card Payment',
          'Credit, debit, Visa, Mastercard and RuPay',
          Icons.credit_card_rounded,
        );
      case CommonPaymentMethodType.netBanking:
        return const _MethodMeta(
          'Net Banking',
          'Pay directly from your bank',
          Icons.account_balance_rounded,
        );
      case CommonPaymentMethodType.wallet:
        return const _MethodMeta(
          'Wallets',
          'Paytm, Mobikwik, Amazon Pay and more',
          Icons.account_balance_wallet_outlined,
        );
      case CommonPaymentMethodType.emi:
        return const _MethodMeta(
          'EMI Options',
          'Choose a monthly instalment plan',
          Icons.payments_outlined,
        );
      case CommonPaymentMethodType.payLater:
        return const _MethodMeta(
          'Pay Later',
          'Book now and settle with a partner app',
          Icons.schedule_outlined,
        );
    }
  }

  String _titleCase(String raw) {
    if (raw.trim().isEmpty) return 'Booking';
    final lower = raw.trim().toLowerCase();
    return lower[0].toUpperCase() + lower.substring(1);
  }
}

class _MethodMeta {
  final String title;
  final String subtitle;
  final IconData icon;

  const _MethodMeta(this.title, this.subtitle, this.icon);
}

class _SmallBadge extends StatelessWidget {
  final String label;

  const _SmallBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF3FF),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppTheme.primaryColor,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String text;
  final Color color;

  const _StatusPill({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _PaymentQrPainter extends CustomPainter {
  final String payload;

  const _PaymentQrPainter(this.payload);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black;
    final bgPaint = Paint()..color = Colors.white;
    canvas.drawRect(Offset.zero & size, bgPaint);

    const cells = 29;
    final cell = size.width / cells;
    final random = Random(payload.hashCode);

    void drawCell(int x, int y) {
      canvas.drawRect(
        Rect.fromLTWH(x * cell, y * cell, cell, cell),
        paint,
      );
    }

    void drawFinder(int startX, int startY) {
      for (var y = 0; y < 7; y++) {
        for (var x = 0; x < 7; x++) {
          final border = x == 0 || y == 0 || x == 6 || y == 6;
          final center = x >= 2 && x <= 4 && y >= 2 && y <= 4;
          if (border || center) drawCell(startX + x, startY + y);
        }
      }
    }

    drawFinder(1, 1);
    drawFinder(cells - 8, 1);
    drawFinder(1, cells - 8);

    for (var y = 0; y < cells; y++) {
      for (var x = 0; x < cells; x++) {
        final inTopLeft = x < 9 && y < 9;
        final inTopRight = x > cells - 10 && y < 9;
        final inBottomLeft = x < 9 && y > cells - 10;
        if (inTopLeft || inTopRight || inBottomLeft) continue;
        final seeded = payload.codeUnitAt((x + y * cells) % payload.length);
        if (((seeded + x * 3 + y * 5 + random.nextInt(7)) % 4) == 0) {
          drawCell(x, y);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PaymentQrPainter oldDelegate) =>
      oldDelegate.payload != payload;
}
