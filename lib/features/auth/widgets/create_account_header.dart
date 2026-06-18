import 'package:flutter/material.dart';

class CreateAccountHeader extends StatelessWidget {
  const CreateAccountHeader({
    super.key,
    this.padding = const EdgeInsets.only(bottom: 16),
  });

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Create Account',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Join CognexiaSafar to save trips and check out faster.',
            style: TextStyle(
              color: Color(0xFF6B7A90),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
