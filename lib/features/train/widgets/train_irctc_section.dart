import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TrainIrctcSection extends StatelessWidget {
  const TrainIrctcSection({
    super.key,
    required this.usernameController,
    required this.passwordController,
    required this.emailController,
    required this.mobileController,
    required this.errors,
    required this.onUsernameChanged,
    required this.onPasswordChanged,
    required this.onEmailChanged,
    required this.onMobileChanged,
  });

  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final TextEditingController emailController;
  final TextEditingController mobileController;
  final Map<String, String> errors;
  final ValueChanged<String> onUsernameChanged;
  final ValueChanged<String> onPasswordChanged;
  final ValueChanged<String> onEmailChanged;
  final ValueChanged<String> onMobileChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'IRCTC & Contact Details',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: usernameController,
              decoration: InputDecoration(
                labelText: 'IRCTC username',
                border: const OutlineInputBorder(),
                errorText: errors['username'],
              ),
              onChanged: onUsernameChanged,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'IRCTC password',
                border: const OutlineInputBorder(),
                errorText: errors['password'],
              ),
              onChanged: onPasswordChanged,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'Email',
                border: const OutlineInputBorder(),
                errorText: errors['email'],
              ),
              onChanged: onEmailChanged,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: mobileController,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              decoration: InputDecoration(
                labelText: 'Mobile number',
                border: const OutlineInputBorder(),
                errorText: errors['mobile'],
              ),
              onChanged: onMobileChanged,
            ),
          ],
        ),
      ),
    );
  }
}
