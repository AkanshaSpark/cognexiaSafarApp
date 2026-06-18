import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class EditProfileScreen extends StatefulWidget {
  final String currentEmail;

  const EditProfileScreen({
    super.key,
    required this.currentEmail,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen>
    with SingleTickerProviderStateMixin {
  // ── Form ───────────────────────────────────────────────────────
  final _formKey = GlobalKey<FormState>();

  late TextEditingController emailController;
  final TextEditingController nameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController currentPasswordController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  // ── Visibility Toggles ─────────────────────────────────────────
  bool obscureCurrent = true;
  bool obscureNew = true;
  bool obscureConfirm = true;

  // ── State ──────────────────────────────────────────────────────
  bool showPasswordFields = false; // Toggle for password section
  bool _isSaving = false;

  // ── Password Strength ──────────────────────────────────────────
  String _passwordStrength = '';
  Color _strengthColor = Colors.transparent;
  double _strengthProgress = 0;

  // ── Animation ─────────────────────────────────────────────────
  late AnimationController _animController;
  late Animation<double> _rotateAnim;

  @override
  void initState() {
    super.initState();
    emailController = TextEditingController(text: widget.currentEmail);
    nameController.text = 'Guest User';
    newPasswordController.addListener(_checkPasswordStrength);

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _rotateAnim = Tween<double>(begin: 0, end: 0.5).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    nameController.dispose();
    mobileController.dispose();
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    _animController.dispose();
    super.dispose();
  }

  // ── Toggle Password Section ────────────────────────────────────
  void _togglePasswordSection() {
    setState(() => showPasswordFields = !showPasswordFields);
    if (showPasswordFields) {
      _animController.forward();
    } else {
      _animController.reverse();
      // Clear fields when hiding
      currentPasswordController.clear();
      newPasswordController.clear();
      confirmPasswordController.clear();
      _passwordStrength = '';
      _strengthProgress = 0;
    }
  }

  // ── Password Strength ──────────────────────────────────────────
  void _checkPasswordStrength() {
    final pass = newPasswordController.text;
    if (pass.isEmpty) {
      setState(() {
        _passwordStrength = '';
        _strengthColor = Colors.transparent;
        _strengthProgress = 0;
      });
      return;
    }

    bool hasUpper = pass.contains(RegExp(r'[A-Z]'));
    bool hasLower = pass.contains(RegExp(r'[a-z]'));
    bool hasDigit = pass.contains(RegExp(r'[0-9]'));
    bool hasSpecial = pass.contains(RegExp(r'[!@#\$&*~%^()_+=\-]'));
    int score = [hasUpper, hasLower, hasDigit, hasSpecial].where((e) => e).length;

    setState(() {
      if (pass.length < 6) {
        _passwordStrength = 'Too Short';
        _strengthColor = const Color(0xFFD81B60);
        _strengthProgress = 0.15;
      } else if (score <= 2) {
        _passwordStrength = 'Weak';
        _strengthColor = const Color(0xFFFB8A00);
        _strengthProgress = 0.35;
      } else if (score == 3) {
        _passwordStrength = 'Medium';
        _strengthColor = const Color(0xFFC89200);
        _strengthProgress = 0.65;
      } else {
        _passwordStrength = 'Strong';
        _strengthColor = const Color(0xFF43A047);
        _strengthProgress = 1.0;
      }
    });
  }

  // ── Save ───────────────────────────────────────────────────────
  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white, size: 20),
            SizedBox(width: 10),
            Text('Profile updated successfully!'),
          ],
        ),
        backgroundColor: const Color(0xFF43A047),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );

    Navigator.pop(context, {
      'name': nameController.text.trim(),
      'email': emailController.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.blue,
        title: const Text(
          'Edit Profile',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
        child: Form(
          key: _formKey,
          child: Column(
            children: [

              // ══════════════════════════════════════════════
              // AVATAR CARD
              // ══════════════════════════════════════════════
              _buildCard(
                child: Center(
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          CircleAvatar(
                            radius: 45,
                            backgroundColor: Colors.blue.shade50,
                            child: Text(
                              nameController.text.isNotEmpty
                                  ? nameController.text[0].toUpperCase()
                                  : 'G',
                              style: const TextStyle(
                                color: Colors.blue,
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        nameController.text,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        emailController.text,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // ══════════════════════════════════════════════
              // PERSONAL INFO CARD
              // ══════════════════════════════════════════════
              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionHeader(Icons.person_outline, 'Personal Info'),
                    const SizedBox(height: 16),

                    // Full Name
                    // Rule: Required | Letters only | Min 3 chars
                    _buildLabel('Full Name'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: _inputDecoration(
                        hint: 'Enter your full name',
                        icon: Icons.person_outline,
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Name is required';
                        }
                        if (val.trim().length < 3) {
                          return 'Name must be at least 3 characters';
                        }
                        if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(val.trim())) {
                          return 'Name must contain only letters';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // Email
                    // Rule: Required | Valid email format
                    _buildLabel('Email Address'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _inputDecoration(
                        hint: 'Enter your email',
                        icon: Icons.email_outlined,
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Email is required';
                        }
                        if (!RegExp(r'^[\w-.]+@([\w-]+\.)+[\w]{2,4}$')
                            .hasMatch(val.trim())) {
                          return 'Enter a valid email (e.g. user@gmail.com)';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // Mobile
                    // Rule: Required | 10 digits | Starts with 6-9
                    _buildLabel('Mobile Number'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: mobileController,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      decoration: _inputDecoration(
                        hint: 'Enter 10-digit mobile number',
                        icon: Icons.phone_outlined,
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Mobile number is required';
                        }
                        if (val.trim().length != 10) {
                          return 'Must be exactly 10 digits';
                        }
                        if (!RegExp(r'^[6-9][0-9]{9}$').hasMatch(val.trim())) {
                          return 'Enter a valid Indian mobile number';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ══════════════════════════════════════════════
              // CHANGE PASSWORD CARD
              // ══════════════════════════════════════════════
              _buildCard(
                child: Column(
                  children: [

                    // ── Toggle Button ──────────────────────
                    InkWell(
                      onTap: _togglePasswordSection,
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: showPasswordFields
                                    ? Colors.blue
                                    : Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.lock_outline,
                                size: 20,
                                color: showPasswordFields
                                    ? Colors.white
                                    : Colors.blue,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Change Password',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.blue,
                                    ),
                                  ),
                                  Text(
                                    showPasswordFields
                                        ? 'Tap to collapse'
                                        : 'Tap to expand',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            RotationTransition(
                              turns: _rotateAnim,
                              child: const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: Colors.blue,
                                size: 26,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // ── Animated Password Fields ───────────
                    AnimatedCrossFade(
                      firstChild: const SizedBox(width: double.infinity),
                      secondChild: _buildPasswordFields(),
                      crossFadeState: showPasswordFields
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                      duration: const Duration(milliseconds: 350),
                      sizeCurve: Curves.easeInOut,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ══════════════════════════════════════════════
              // SAVE BUTTON
              // ══════════════════════════════════════════════
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.blue.withValues(alpha: 0.6),
                    elevation: 2,
                    shadowColor: Colors.blue.withValues(alpha: 0.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _isSaving ? null : _saveProfile,
                  child: _isSaving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check_circle_outline, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Save Changes',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════
  // PASSWORD FIELDS WIDGET
  // ══════════════════════════════════════════════════════════════
  Widget _buildPasswordFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Divider(color: Colors.grey.shade100, thickness: 1.5),
        const SizedBox(height: 16),

        // Current Password
        // Rule: Required when section is expanded | Min 6 chars
        _buildLabel('Current Password'),
        const SizedBox(height: 6),
        TextFormField(
          controller: currentPasswordController,
          obscureText: obscureCurrent,
          decoration: _inputDecoration(
            hint: 'Enter current password',
            icon: Icons.lock_outline,
          ).copyWith(
            suffixIcon: _eyeToggle(
              obscure: obscureCurrent,
              onTap: () => setState(() => obscureCurrent = !obscureCurrent),
            ),
          ),
          validator: (val) {
            if (!showPasswordFields) return null;
            if (val == null || val.isEmpty) {
              return 'Current password is required';
            }
            if (val.length < 6) {
              return 'Must be at least 6 characters';
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        // New Password
        // Rule: Optional | Min 8 | 1 Uppercase | 1 Number | 1 Special | ≠ Current
        _buildLabel('New Password'),
        const SizedBox(height: 6),
        TextFormField(
          controller: newPasswordController,
          obscureText: obscureNew,
          decoration: _inputDecoration(
            hint: 'Enter new password',
            icon: Icons.lock_open_outlined,
          ).copyWith(
            suffixIcon: _eyeToggle(
              obscure: obscureNew,
              onTap: () => setState(() => obscureNew = !obscureNew),
            ),
          ),
          validator: (val) {
            if (!showPasswordFields || (val == null || val.isEmpty)) {
              return null;
            }
            if (val.length < 8) return 'Must be at least 8 characters';
            if (!RegExp(r'[A-Z]').hasMatch(val)) {
              return 'Must contain at least 1 uppercase letter';
            }
            if (!RegExp(r'[0-9]').hasMatch(val)) {
              return 'Must contain at least 1 number';
            }
            if (!RegExp(r'[!@#\$&*~%^()_+=\-]').hasMatch(val)) {
              return 'Must contain at least 1 special character';
            }
            if (val == currentPasswordController.text) {
              return 'New password cannot be same as current';
            }
            return null;
          },
        ),

        // Password Strength Bar
        if (_passwordStrength.isNotEmpty) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: _strengthProgress,
                    backgroundColor: Colors.grey.shade200,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(_strengthColor),
                    minHeight: 5,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                _passwordStrength,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _strengthColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Min 8 chars • 1 Uppercase • 1 Number • 1 Special char',
            style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
          ),
        ],

        const SizedBox(height: 16),

        // Confirm Password
        // Rule: Required if new password filled | Must match new password
        _buildLabel('Confirm Password'),
        const SizedBox(height: 6),
        TextFormField(
          controller: confirmPasswordController,
          obscureText: obscureConfirm,
          decoration: _inputDecoration(
            hint: 'Re-enter new password',
            icon: Icons.lock_reset_outlined,
          ).copyWith(
            suffixIcon: _eyeToggle(
              obscure: obscureConfirm,
              onTap: () => setState(() => obscureConfirm = !obscureConfirm),
            ),
          ),
          validator: (val) {
            if (!showPasswordFields) return null;
            if (newPasswordController.text.isNotEmpty) {
              if (val == null || val.isEmpty) {
                return 'Please confirm your new password';
              }
              if (val != newPasswordController.text) {
                return 'Passwords do not match';
              }
            }
            return null;
          },
        ),

        const SizedBox(height: 4),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════════
  // HELPER WIDGETS
  // ══════════════════════════════════════════════════════════════

  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _sectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.blue),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Color(0xFF374151),
      ),
    );
  }

  Widget _eyeToggle({required bool obscure, required VoidCallback onTap}) {
    return IconButton(
      icon: Icon(
        obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        color: Colors.grey.shade400,
        size: 20,
      ),
      onPressed: onTap,
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
      prefixIcon: Icon(icon, color: Colors.grey.shade400, size: 20),
      filled: true,
      fillColor: const Color(0xFFF9FAFB),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.blue, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFD81B60), width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFD81B60), width: 1.8),
      ),
      errorStyle: const TextStyle(fontSize: 11.5),
    );
  }
}