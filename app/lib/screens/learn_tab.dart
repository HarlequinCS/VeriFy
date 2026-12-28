import 'package:flutter/material.dart';

import '../glass.dart';
import '../models/guides.dart';
import '../services/api_client.dart';
import '../settings.dart';

String _words(BuildContext context, Words words) =>
    context.tr(words.$1, words.$2);

class LearnTab extends StatelessWidget {
  const LearnTab({super.key, required this.api});

  final ApiClient api;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.only(bottom: 16),
    children: [
      PageTitle(context.tr('Learn', 'Belajar')),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Panel(
              title: context.tr('Scam or genuine?', 'Scam atau tulen?'),
              children: [
                Text(
                  context.tr(
                    'Test yourself with ${quiz.length} messages.',
                    'Uji diri anda dengan ${quiz.length} mesej.',
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => openPage(context, QuizScreen(api: api)),
                  child: Text(context.tr('Start the quiz', 'Mula kuiz')),
                ),
              ],
            ),
            for (final guide in guides)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Glass(
                  radius: 22,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    leading: Icon(
                      guide.icon,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    title: Text(_words(context, guide.title)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => openPage(context, GuideScreen(guide: guide)),
                  ),
                ),
              ),
          ],
        ),
      ),
    ],
  );
}

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key, required this.guide});

  final Guide guide;

  @override
  Widget build(BuildContext context) => SubPage(
    title: _words(context, guide.title),
    children: [
      Panel(
        title: context.tr('How it works', 'Bagaimana ia berlaku'),
        children: [Text(_words(context, guide.how))],
      ),
      Panel(
        title: context.tr('Warning signs', 'Tanda amaran'),
        children: [
          for (final sign in guide.signs)
            Point(
              _words(context, sign),
              icon: Icons.warning_amber_rounded,
              color: Theme.of(context).colorScheme.error,
            ),
        ],
      ),
      Panel(
        title: context.tr('What to do', 'Apa yang perlu dibuat'),
        children: [
          Point(
            _words(context, guide.action),
            icon: Icons.check_circle_outline,
          ),
        ],
      ),
    ],
  );
}

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.api});

  final ApiClient api;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _index = 0;
  int _right = 0;
  bool? _answer;

  Future<void> _next() async {
    setState(() {
      _index++;
      _answer = null;
    });
    if (_index < quiz.length) return;
    try {
      await widget.api.saveQuiz((_right * 100 / quiz.length).round());
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    }
  }

  void _choose(bool scam) => setState(() {
    _answer = scam;
    if (scam == quiz[_index].isScam) _right++;
  });

  @override
  Widget build(BuildContext context) => SubPage(
    title: context.tr('Scam or genuine?', 'Scam atau tulen?'),
    children: _index < quiz.length ? _question() : _score(),
  );

  List<Widget> _question() {
    final question = quiz[_index];
    final correct = _answer == question.isScam;
    return [
      Text(
        context.tr(
          'Message ${_index + 1} of ${quiz.length}',
          'Mesej ${_index + 1} daripada ${quiz.length}',
        ),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 12),
      Panel(
        children: [
          Text(
            _words(context, question.message),
            style: const TextStyle(fontSize: 19, height: 1.4),
          ),
        ],
      ),
      if (_answer == null) ...[
        FilledButton(
          onPressed: () => _choose(true),
          child: Text(context.tr("It's a scam", 'Ini scam')),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: () => _choose(false),
          child: Text(context.tr("It's genuine", 'Ini tulen')),
        ),
      ] else ...[
        Panel(
          title: correct
              ? context.tr('Correct!', 'Betul!')
              : context.tr('Not quite', 'Kurang tepat'),
          children: [
            Point(
              _words(context, question.why),
              icon: correct ? Icons.check_circle_outline : Icons.info_outline,
            ),
          ],
        ),
        FilledButton(
          onPressed: _next,
          child: Text(
            _index == quiz.length - 1
                ? context.tr('See my score', 'Lihat markah saya')
                : context.tr('Next', 'Seterusnya'),
          ),
        ),
      ],
    ];
  }

  List<Widget> _score() => [
    Panel(
      children: [
        Icon(
          Icons.emoji_events_outlined,
          size: 72,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 12),
        Text(
          context.tr(
            'You got $_right of ${quiz.length} right',
            'Anda betul $_right daripada ${quiz.length}',
          ),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          _right == quiz.length
              ? context.tr(
                  "Perfect. You've earned the Scam smart badge.",
                  'Sempurna. Anda mendapat lencana Bijak scam.',
                )
              : context.tr(
                  'Read the guides and try again for a perfect score.',
                  'Baca panduan dan cuba lagi untuk markah penuh.',
                ),
          textAlign: TextAlign.center,
        ),
      ],
    ),
    FilledButton(
      onPressed: () => setState(() {
        _index = 0;
        _right = 0;
      }),
      child: Text(context.tr('Try again', 'Cuba lagi')),
    ),
  ];
}
