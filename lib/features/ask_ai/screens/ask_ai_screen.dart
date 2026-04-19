import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routes/app_router.dart';

class AskAiScreen extends StatefulWidget {
  const AskAiScreen({super.key});

  @override
  State<AskAiScreen> createState() => _AskAiScreenState();
}

class _AskAiScreenState extends State<AskAiScreen> {
  final TextEditingController _controller = TextEditingController();

  final List<_ChatMessage> _messages = [];

  static const List<String> _suggestedQuestions = [
    'Is hair loss normal after transplant?',
    'When can I wash my hair?',
    'What causes itching on the scalp?',
    'How long until I see results?',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _sendQuestion([String? prefilled]) {
    final text = (prefilled ?? _controller.text).trim();
    if (text.isEmpty) return;

    _controller.clear();

    setState(() {
      _messages.add(_ChatMessage(text: text, isUser: true));
      _messages.add(_ChatMessage(text: _buildReply(text), isUser: false));
    });
  }

  String _buildReply(String question) {
    final q = question.toLowerCase();

    if (q.contains('loss') || q.contains('shedding')) {
      return 'Yes, temporary shedding is usually normal in the first weeks after transplant. This phase is often called shock loss. New growth typically starts around months 3 to 4. If you notice severe pain, pus, or rapidly worsening redness, contact your clinic.';
    }

    if (q.contains('wash')) {
      return 'Most clinics allow gentle washing after 48 to 72 hours, but always follow your surgeon\'s instructions first. Use lukewarm water, low pressure, and avoid rubbing the graft area during early recovery.';
    }

    if (q.contains('itch')) {
      return 'Itching is common while the scalp heals. Keep the area moisturized only with products approved by your clinic, avoid scratching, and continue your prescribed aftercare routine.';
    }

    if (q.contains('result') || q.contains('growth')) {
      return 'Initial visible growth often appears around months 3 to 4, with stronger cosmetic improvement between months 6 and 9. Final density can take 12 months or more depending on your case.';
    }

    return 'Thanks for your question. I can help with transplant recovery timelines, washing guidance, shedding, itching, medication reminders, and warning signs. Share your concern and I will guide you step-by-step.';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F4),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              color: scheme.surface,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
              child: const Center(
                child: Text(
                  'Ask AI',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF101215),
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                children: [
                  Container(
                    width: 108,
                    height: 108,
                    decoration: BoxDecoration(
                      color: const Color(0xFF030303),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Icon(
                      Icons.smart_toy_rounded,
                      size: 52,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Ask me anything about\nyour recovery',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w800,
                      height: 1.08,
                      color: Color(0xFF101215),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'I\'m trained on hair transplant recovery knowledge to help guide you.',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF676A71),
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Suggested questions',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF101215),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ..._suggestedQuestions.map(
                    (q) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _QuestionTile(
                        text: q,
                        onTap: () => _sendQuestion(q),
                      ),
                    ),
                  ),
                  if (_messages.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Text(
                      'Conversation',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF101215),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ..._messages.map((msg) => _ChatBubble(message: msg)),
                  ],
                  const SizedBox(height: 20),
                ],
              ),
            ),
            Container(
              color: scheme.surface,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 56,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F0F1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE1E1E3)),
                      ),
                      child: TextField(
                        controller: _controller,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendQuestion(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF101215),
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Ask about your recovery...',
                          hintStyle: TextStyle(
                            color: Color(0xFF9FA1A6),
                            fontWeight: FontWeight.w600,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 16, vertical: 16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 56,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _sendQuestion,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF000000),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: const Icon(Icons.send_rounded, size: 24),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const _BottomBar(),
    );
  }
}

class _QuestionTile extends StatelessWidget {
  const _QuestionTile({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE3E3E6)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF101215),
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFFB0B2B7),
                size: 30,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message});

  final _ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final align =
        message.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final bg = message.isUser ? const Color(0xFF101215) : Colors.white;
    final fg = message.isUser ? Colors.white : const Color(0xFF101215);

    return Column(
      crossAxisAlignment: align,
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE3E3E6)),
          ),
          child: Text(
            message.text,
            style: TextStyle(
              color: fg,
              fontSize: 14,
              height: 1.35,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      height: 84,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          top: BorderSide(color: scheme.onSurface.withValues(alpha: 0.1)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(
            icon: Icons.home_filled,
            label: 'Home',
            onTap: () => context.go(AppRoutes.home),
          ),
          _NavItem(
            icon: Icons.medical_services_outlined,
            label: 'Treatment',
            onTap: () => context.go(AppRoutes.treatment),
          ),
          const _NavItem(
            icon: Icons.smart_toy_outlined,
            label: 'Ask AI',
            active: true,
          ),
          _NavItem(
            icon: Icons.photo_camera_outlined,
            label: 'Scan',
            highlighted: true,
            onTap: () => context.go(AppRoutes.scan),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    this.active = false,
    this.highlighted = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final bool highlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg =
        active ? scheme.onSurface : scheme.onSurface.withValues(alpha: 0.55);

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 50,
            height: 38,
            decoration: BoxDecoration(
              color: highlighted ? scheme.onSurface : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: highlighted ? scheme.surface : fg,
              size: 23,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: active ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatMessage {
  const _ChatMessage({required this.text, required this.isUser});

  final String text;
  final bool isUser;
}
