import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});
  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  bool _showLogin = false;
  bool _showRegister = false;
  String _selectedRole = 'resident';

  @override
  Widget build(BuildContext context) {
    if (_showLogin) return _LoginView(onBack: () => setState(() { _showLogin = false; _showRegister = false; }));
    if (_showRegister) return _RegisterView(initialRole: _selectedRole, onBack: () => setState(() { _showRegister = false; }));

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.navy, AppColors.navy3, Color(0xFF0D3060)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                children: [
                  // Logo
                  Container(
                    width: 88, height: 88,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [AppColors.gold, AppColors.gold3]),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: AppColors.gold.withValues(alpha: .2), blurRadius: 24, spreadRadius: 4),
                        BoxShadow(color: AppColors.gold.withValues(alpha: .1), blurRadius: 48, spreadRadius: 8),
                      ],
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('BPS', style: AppText.playfair(size: 22, weight: FontWeight.w900, color: Colors.white)),
                          Text('PORTAL', style: AppText.dmSans(size: 7, weight: FontWeight.w700, color: Colors.white70)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Title
                  Text(
                    'Barangay Portal',
                    style: AppText.playfair(size: 26, weight: FontWeight.w700, color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Online Management & Public Disclosure',
                    style: AppText.dmSans(size: 13, color: Colors.white54),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 44),
                  Text(
                    'SIGN IN AS',
                    style: AppText.dmSans(size: 11, weight: FontWeight.w700, color: Colors.white38),
                  ),
                  const SizedBox(height: 18),

                  // Role cards
                  Wrap(
                    spacing: 14, runSpacing: 14,
                    alignment: WrapAlignment.center,
                    children: [
                      _RoleCard(
                        icon: '🔒', title: 'Administrator',
                        desc: 'Full system access & management',
                        color: AppColors.red,
                        onTap: () => setState(() { _selectedRole = 'admin'; _showLogin = true; }),
                      ),
                      _RoleCard(
                        icon: '⚖️', title: 'Official',
                        desc: 'Process requests & issue documents',
                        color: AppColors.teal,
                        onTap: () => setState(() { _selectedRole = 'official'; _showLogin = true; }),
                      ),
                      _RoleCard(
                        icon: '🏘️', title: 'Resident',
                        desc: 'Request documents & stay informed',
                        color: AppColors.green,
                        onTap: () => setState(() { _selectedRole = 'resident'; _showLogin = true; }),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),
                  TextButton(
                    onPressed: () => setState(() { _selectedRole = 'resident'; _showRegister = true; }),
                    child: Text(
                      'New resident? Create an account',
                      style: AppText.dmSans(size: 13, color: AppColors.gold2),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

extension on AppText {
  static TextStyle dmSans({double size = 14, FontWeight weight = FontWeight.w400, Color color = AppColors.ink, double size2 = 0}) =>
      AppText.dmSans(size: size, weight: weight, color: color);
}

class _RoleCard extends StatefulWidget {
  final String icon;
  final String title;
  final String desc;
  final Color color;
  final VoidCallback onTap;

  const _RoleCard({required this.icon, required this.title, required this.desc, required this.color, required this.onTap});

  @override
  State<_RoleCard> createState() => _RoleCardState();
}

class _RoleCardState extends State<_RoleCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          width: 190,
          transform: Matrix4.translationValues(0, _hovered ? -6 : 0, 0),
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: _hovered ? Colors.white.withValues(alpha: .14) : Colors.white.withValues(alpha: .07),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: _hovered ? AppColors.gold2 : Colors.white.withValues(alpha: .13),
              width: 1.5,
            ),
            boxShadow: _hovered
                ? [const BoxShadow(color: Color(0x55000000), blurRadius: 36, offset: Offset(0, 16))]
                : [],
          ),
          child: Column(
            children: [
              Container(
                width: 52, height: 52,
                decoration: BoxDecoration(
                  color: widget.color.withValues(alpha: .2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(child: Text(widget.icon, style: const TextStyle(fontSize: 24))),
              ),
              const SizedBox(height: 12),
              Text(widget.title, style: AppText.playfair(size: 15, weight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 5),
              Text(widget.desc, style: AppText.dmSans(size: 11, color: Colors.white54), textAlign: TextAlign.center),
              const SizedBox(height: 14),
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                decoration: BoxDecoration(
                  color: _hovered ? AppColors.gold2 : Colors.transparent,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: _hovered ? AppColors.gold2 : Colors.white.withValues(alpha: .2),
                    width: 1.5,
                  ),
                ),
                child: Text(
                  'Enter Portal',
                  style: AppText.dmSans(size: 11, weight: FontWeight.w600, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Login View ───────────────────────────────────────────────
class _LoginView extends StatefulWidget {
  final VoidCallback onBack;
  const _LoginView({required this.onBack});
  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  Future<void> _login() async {
    if (_emailCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
      setState(() => _error = 'Please fill in all fields.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    final appState = context.read<AppState>();
    final ok = await appState.signIn(_emailCtrl.text.trim(), _passCtrl.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (!ok) setState(() => _error = appState.errorMessage);
    // Navigation handled by auth stream in main
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [AppColors.navy, AppColors.navy3, Color(0xFF0D3060)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  children: [
                    // Back
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: widget.onBack,
                        icon: const Icon(Icons.arrow_back_ios, color: Colors.white54, size: 14),
                        label: Text('Back', style: AppText.dmSans(size: 13, color: Colors.white54)),
                      ),
                    ),
                    const SizedBox(height: 24),

                    Container(
                      width: 60, height: 60,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [AppColors.gold, AppColors.gold3]),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(child: Text('🏛️', style: TextStyle(fontSize: 28))),
                    ),
                    const SizedBox(height: 20),
                    Text('Sign In', style: AppText.playfair(size: 24, color: Colors.white)),
                    const SizedBox(height: 8),
                    Text('Access the Barangay Portal', style: AppText.dmSans(size: 13, color: Colors.white54)),
                    const SizedBox(height: 32),

                    // Form
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .07),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withValues(alpha: .12)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_error != null) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.red.withValues(alpha: .15),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.red.withValues(alpha: .3)),
                              ),
                              child: Text(_error!, style: AppText.dmSans(size: 12, color: Colors.redAccent)),
                            ),
                            const SizedBox(height: 16),
                          ],
                          _buildField('Email', _emailCtrl, hint: 'you@portal.ph', keyboardType: TextInputType.emailAddress),
                          const SizedBox(height: 14),
                          _buildField('Password', _passCtrl, hint: '••••••••', obscure: _obscure,
                            suffix: IconButton(
                              icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: Colors.white38, size: 18),
                              onPressed: () => setState(() => _obscure = !_obscure),
                            ),
                          ),
                          const SizedBox(height: 22),
                          ElevatedButton(
                            onPressed: _loading ? null : _login,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.gold2,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: _loading
                                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                : Text('Sign In', style: AppText.dmSans(size: 14, weight: FontWeight.w600, color: Colors.white)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Demo: admin@portal.ph / official@portal.ph / resident@portal.ph\nPassword: barangay123',
                      style: AppText.dmSans(size: 11, color: Colors.white30),
                      textAlign: TextAlign.center,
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

  Widget _buildField(String label, TextEditingController ctrl, {
    String hint = '', bool obscure = false, TextInputType? keyboardType, Widget? suffix,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.dmSans(size: 12, weight: FontWeight.w600, color: Colors.white70)),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctrl,
          obscureText: obscure,
          keyboardType: keyboardType,
          style: AppText.dmSans(size: 13, color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppText.dmSans(size: 13, color: Colors.white38),
            filled: true,
            fillColor: Colors.white.withValues(alpha: .08),
            suffixIcon: suffix,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.white.withValues(alpha: .15)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.white.withValues(alpha: .15)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.gold2),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Register View ─────────────────────────────────────────────
class _RegisterView extends StatefulWidget {
  final String initialRole;
  final VoidCallback onBack;
  const _RegisterView({required this.initialRole, required this.onBack});
  @override
  State<_RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<_RegisterView> {
  final _nameCtrl  = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  String _purok = 'Purok 1';
  bool _loading = false;
  String? _error;

  Future<void> _register() async {
    if (_nameCtrl.text.isEmpty || _emailCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
      setState(() => _error = 'Please fill in all fields.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    final ok = await context.read<AppState>().signUp(
      email: _emailCtrl.text.trim(),
      password: _passCtrl.text,
      name: _nameCtrl.text.trim(),
      role: 'resident',
      purok: _purok,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (!ok) setState(() => _error = context.read<AppState>().errorMessage);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [AppColors.navy, AppColors.navy3],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: widget.onBack,
                        icon: const Icon(Icons.arrow_back_ios, color: Colors.white54, size: 14),
                        label: Text('Back', style: AppText.dmSans(size: 13, color: Colors.white54)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text('Create Account', style: AppText.playfair(size: 24, color: Colors.white)),
                    const SizedBox(height: 8),
                    Text('Register as a Resident', style: AppText.dmSans(size: 13, color: Colors.white54)),
                    const SizedBox(height: 28),
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .07),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withValues(alpha: .12)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_error != null) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(color: AppColors.red.withValues(alpha: .15), borderRadius: BorderRadius.circular(8)),
                              child: Text(_error!, style: AppText.dmSans(size: 12, color: Colors.redAccent)),
                            ),
                            const SizedBox(height: 14),
                          ],
                          _field('Full Name', _nameCtrl, hint: 'Juan dela Cruz'),
                          const SizedBox(height: 12),
                          _field('Email', _emailCtrl, hint: 'juan@portal.ph', keyboardType: TextInputType.emailAddress),
                          const SizedBox(height: 12),
                          _field('Password', _passCtrl, hint: 'Min. 6 characters', obscure: true),
                          const SizedBox(height: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Purok', style: AppText.dmSans(size: 12, weight: FontWeight.w600, color: Colors.white70)),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<String>(
                                initialValue: _purok,
                                dropdownColor: AppColors.navy2,
                                style: AppText.dmSans(size: 13, color: Colors.white),
                                decoration: InputDecoration(
                                  filled: true, fillColor: Colors.white.withValues(alpha: .08),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.white.withValues(alpha: .15))),
                                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.white.withValues(alpha: .15))),
                                ),
                                items: List.generate(6, (i) => 'Purok ${i + 1}')
                                    .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                                    .toList(),
                                onChanged: (v) => setState(() => _purok = v!),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),
                          ElevatedButton(
                            onPressed: _loading ? null : _register,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.green,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: _loading
                                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                : Text('Register', style: AppText.dmSans(size: 14, weight: FontWeight.w600, color: Colors.white)),
                          ),
                        ],
                      ),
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

  Widget _field(String label, TextEditingController ctrl, {String hint = '', bool obscure = false, TextInputType? keyboardType}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.dmSans(size: 12, weight: FontWeight.w600, color: Colors.white70)),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctrl, obscureText: obscure, keyboardType: keyboardType,
          style: AppText.dmSans(size: 13, color: Colors.white),
          decoration: InputDecoration(
            hintText: hint, hintStyle: AppText.dmSans(size: 13, color: Colors.white38),
            filled: true, fillColor: Colors.white.withValues(alpha: .08),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.white.withValues(alpha: .15))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.white.withValues(alpha: .15))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.gold2)),
          ),
        ),
      ],
    );
  }
}
