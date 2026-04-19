import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routes/app_router.dart';

enum _GenderOption { male, female, other }

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  int _step = 0;
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  _GenderOption _gender = _GenderOption.male;

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  void _continue() {
    if (_step == 0 && _nameController.text.trim().isEmpty) {
      _showMessage('Please enter your full name');
      return;
    }
    if (_step == 2) {
      final age = int.tryParse(_ageController.text.trim());
      if (age == null || age < 10 || age > 100) {
        _showMessage('Please enter a valid age');
        return;
      }
      context.go(AppRoutes.home);
      return;
    }

    setState(() => _step += 1);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F5EF),
      body: SafeArea(
        child: Column(
          children: [
            _Header(step: _step),
            const SizedBox(height: 28),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildStepCard(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepCard() {
    switch (_step) {
      case 0:
        return _NameStep(
          controller: _nameController,
          onContinue: _continue,
        );
      case 1:
        return _GenderStep(
          selected: _gender,
          onSelected: (value) => setState(() => _gender = value),
          onContinue: _continue,
        );
      default:
        return _AgeStep(
          controller: _ageController,
          onContinue: _continue,
        );
    }
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    final titles = ['What\'s your name?', 'Your gender', 'How old are you?'];
    final subtitles = [
      'Let\'s personalize your experience.',
      'This helps us tailor treatment insights.',
      'Age helps us optimize your recovery timeline.',
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 26),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF141922), Color(0xFF1E2734)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: List.generate(3, (index) {
              final active = index <= step;
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: index == 2 ? 0 : 8),
                  height: 6,
                  decoration: BoxDecoration(
                    color: active
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 26),
          Text(
            titles[step],
            style: const TextStyle(
              fontSize: 52,
              height: 0.95,
              letterSpacing: -1.3,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            subtitles[step],
            style: const TextStyle(
              fontSize: 17,
              height: 1.3,
              fontWeight: FontWeight.w600,
              color: Color(0xFFC8C8C8),
            ),
          ),
        ],
      ),
    );
  }
}

class _NameStep extends StatelessWidget {
  const _NameStep({
    required this.controller,
    required this.onContinue,
  });

  final TextEditingController controller;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Full Name',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: controller,
            decoration: _textFieldDecoration('Enter your full name'),
          ),
          const SizedBox(height: 20),
          _PrimaryButton(label: 'Continue', onPressed: onContinue),
        ],
      ),
    );
  }
}

class _GenderStep extends StatelessWidget {
  const _GenderStep({
    required this.selected,
    required this.onSelected,
    required this.onContinue,
  });

  final _GenderOption selected;
  final ValueChanged<_GenderOption> onSelected;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Column(
        children: [
          _GenderTile(
            icon: Icons.male,
            label: 'Male',
            isSelected: selected == _GenderOption.male,
            onTap: () => onSelected(_GenderOption.male),
          ),
          const SizedBox(height: 12),
          _GenderTile(
            icon: Icons.female,
            label: 'Female',
            isSelected: selected == _GenderOption.female,
            onTap: () => onSelected(_GenderOption.female),
          ),
          const SizedBox(height: 12),
          _GenderTile(
            icon: Icons.transgender,
            label: 'Other',
            isSelected: selected == _GenderOption.other,
            onTap: () => onSelected(_GenderOption.other),
          ),
          const SizedBox(height: 20),
          _PrimaryButton(label: 'Continue', onPressed: onContinue),
        ],
      ),
    );
  }
}

class _AgeStep extends StatelessWidget {
  const _AgeStep({
    required this.controller,
    required this.onContinue,
  });

  final TextEditingController controller;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Age',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: _textFieldDecoration('Enter your age'),
          ),
          const SizedBox(height: 20),
          _PrimaryButton(label: 'Complete Setup', onPressed: onContinue),
        ],
      ),
    );
  }
}

class _CardShell extends StatelessWidget {
  const _CardShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E2E2), width: 1.4),
      ),
      child: child,
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF000000),
          foregroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _GenderTile extends StatelessWidget {
  const _GenderTile({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = isSelected ? const Color(0xFF000000) : const Color(0xFFF8F8F8);
    final fg = isSelected ? Colors.white : const Color(0xFF111111);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFD6D6D6), width: 1.3),
        ),
        child: Row(
          children: [
            Icon(icon, color: fg, size: 36),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Icon(
              isSelected ? Icons.check_circle : Icons.circle_outlined,
              color: fg.withValues(alpha: isSelected ? 1 : 0.6),
            ),
          ],
        ),
      ),
    );
  }
}

InputDecoration _textFieldDecoration(String hint) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(
      color: Color(0xFFADADAD),
      fontWeight: FontWeight.w600,
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    filled: true,
    fillColor: const Color(0xFFFAFAFA),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFFD5D5D5), width: 1.2),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFF000000), width: 1.4),
    ),
  );
}
