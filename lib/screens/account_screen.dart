import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/auth_user.dart';
import '../providers/auth_provider.dart';
import 'vip_betslips_screen.dart';

const _ink = Color(0xFF101A2D);
const _green = Color(0xFF18B981);

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();
  bool _registerMode = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      children: [
        const Text(
          'Account',
          style: TextStyle(
            color: _ink,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Manage your 247SureBets account and membership.',
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 22),
        if (user == null) _buildAuthForm(auth) else _buildProfile(auth, user),
        const SizedBox(height: 24),
        _AccountInfoTile(
          icon: Icons.insights_rounded,
          title: 'Tips & match insights',
          subtitle: 'Predictions and match information from 247SureBets.',
        ),
        const SizedBox(height: 10),
        _AccountInfoTile(
          icon: Icons.shield_outlined,
          title: 'Bet responsibly',
          subtitle:
              'Tips are informational only. Betting involves risk; never stake more than you can afford to lose.',
        ),
        const SizedBox(height: 20),
        const Center(
          child: Text(
            '247SureBets • Match tips',
            style: TextStyle(color: Colors.black38, fontSize: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildAuthForm(AuthProvider auth) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _registerMode ? 'Create your account' : 'Welcome back',
              style: const TextStyle(
                color: _ink,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _registerMode
                  ? 'Register for free match tips and account access.'
                  : 'Sign in to access your 247SureBets account.',
              style: const TextStyle(color: Colors.black54, fontSize: 13),
            ),
            const SizedBox(height: 18),
            if (_registerMode) ...[
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: _inputDecoration('Name', Icons.person_outline),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter your name'
                    : null,
              ),
              const SizedBox(height: 12),
            ],
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              decoration: _inputDecoration('Email', Icons.email_outlined),
              validator: (value) {
                final email = value?.trim() ?? '';
                return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
                    ? null
                    : 'Enter a valid email address';
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordController,
              obscureText: true,
              autofillHints: _registerMode
                  ? const [AutofillHints.newPassword]
                  : const [AutofillHints.password],
              decoration: _inputDecoration('Password', Icons.lock_outline),
              validator: (value) {
                final password = value ?? '';
                if (password.isEmpty) return 'Enter your password';
                if (_registerMode && password.length < 8) {
                  return 'Use at least 8 characters';
                }
                return null;
              },
            ),
            if (_registerMode) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _confirmationController,
                obscureText: true,
                decoration: _inputDecoration(
                  'Confirm password',
                  Icons.lock_outline,
                ),
                validator: (value) => value != _passwordController.text
                    ? 'Passwords do not match'
                    : null,
              ),
            ],
            if (auth.error != null) ...[
              const SizedBox(height: 12),
              _InlineMessage(message: auth.error!, isError: true),
            ],
            const SizedBox(height: 18),
            FilledButton(
              onPressed: auth.loading ? null : () => _submit(auth),
              style: FilledButton.styleFrom(
                backgroundColor: _green,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: auth.loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(_registerMode ? 'Create account' : 'Sign in'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: auth.loading
                  ? null
                  : () {
                      setState(() => _registerMode = !_registerMode);
                      context.read<AuthProvider>().clearError();
                    },
              child: Text(
                _registerMode
                    ? 'Already have an account? Sign in'
                    : 'New to 247SureBets? Create account',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfile(AuthProvider auth, AuthUser user) {
    final accessColor = user.isAdmin || user.isVip ? _green : Colors.blueGrey;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _ink,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 25,
                backgroundColor: Color(0xFF263B52),
                child: Icon(Icons.person_rounded, color: _green, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name.isEmpty ? 'Your account' : user.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    if (user.email.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        user.email,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                    const SizedBox(height: 9),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: accessColor.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        user.accessLevel.toUpperCase(),
                        style: TextStyle(
                          color: accessColor == _green
                              ? const Color(0xFF70E1B7)
                              : Colors.white70,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Sign out',
                onPressed: auth.loading ? null : auth.logout,
                icon: const Icon(Icons.logout_rounded, color: Colors.white70),
              ),
            ],
          ),
        ),
        if (!user.accessDetailsAvailable) ...[
          const SizedBox(height: 10),
          const _InlineMessage(
            message:
                'Your login response did not include roles or plan details. VIP and admin access will stay hidden until the API returns the user access fields.',
            isError: false,
          ),
        ],
        if (user.isVip || user.isAdmin) ...[
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const VipBetslipsScreen()),
            ),
            icon: const Icon(Icons.workspace_premium_rounded),
            label: const Text('Open VIP bet slips'),
            style: FilledButton.styleFrom(
              backgroundColor: _green,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
        if (user.isAdmin && user.permissions.isNotEmpty) ...[
          const SizedBox(height: 18),
          const Text(
            'ADMIN PERMISSIONS',
            style: TextStyle(
              color: Colors.black45,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          for (final permission in user.permissions)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    color: _green,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      permission,
                      style: const TextStyle(color: _ink, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
        ],
        if (!user.isVip && !user.isAdmin && user.accessDetailsAvailable)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: _AccountInfoTile(
              icon: Icons.lock_outline_rounded,
              title: 'Free membership',
              subtitle:
                  'You can browse today’s public predictions. VIP bet slips require an active VIP access level.',
            ),
          ),
      ],
    );
  }

  Future<void> _submit(AuthProvider auth) async {
    if (!_formKey.currentState!.validate()) return;

    if (_registerMode) {
      await auth.register(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        passwordConfirmation: _confirmationController.text,
      );
    } else {
      await auth.login(
        email: _emailController.text,
        password: _passwordController.text,
      );
    }
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    );
  }
}

class _InlineMessage extends StatelessWidget {
  const _InlineMessage({required this.message, required this.isError});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final color = isError ? Colors.red.shade700 : Colors.blueGrey;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        message,
        style: TextStyle(color: color, fontSize: 12, height: 1.4),
      ),
    );
  }
}

class _AccountInfoTile extends StatelessWidget {
  const _AccountInfoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: _green),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: _ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.black54, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
