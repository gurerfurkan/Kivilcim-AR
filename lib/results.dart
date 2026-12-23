import 'package:flutter/material.dart';
import 'data.dart';
import 'frame.dart';

class ResultPage extends StatelessWidget {
  final Score score;
  final bool history, practice;
  const ResultPage(
    this.score, {
    this.history = false,
    this.practice = false,
    super.key,
  });
  @override
  Widget build(BuildContext context) =>
      Panel(history ? 'Maç detayı' : 'Maç sonucu', [
        Center(
          child: Text(
            score.title,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
        Center(
          child: Text(
            '${score.own}  –  ${score.other}',
            style: Theme.of(context).textTheme.displayLarge,
          ),
        ),
        ListTile(
          title: Text('Rakip • ${score.rival}'),
          subtitle: Text('Süre  ${score.duration}'),
        ),
        if (!history && !practice)
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Tekrar oyna'),
          ),
        OutlinedButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(history ? 'Geçmişe dön' : 'Ana menü'),
        ),
      ]);
}

class HistoryPage extends StatelessWidget {
  final List<Score> items;
  const HistoryPage(this.items, {super.key});
  @override
  Widget build(BuildContext context) => Panel('Maç geçmişi', [
    if (items.isEmpty)
      const Text('İlk maçını tamamladığında sonucu burada göreceksin.'),
    for (final s in items)
      MenuItem(
        '${s.date.day}.${s.date.month}.${s.date.year}  •  ${s.rival}   ${s.own}–${s.other}',
        Icons.history,
        () => openPage<bool>(context, ResultPage(s, history: true)),
      ),
  ]);
}
