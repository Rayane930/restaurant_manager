import 'package:flutter/material.dart';

import '../logik.dart';
import '../models.dart';
import '../speicher.dart';

class StatistikSeite extends StatelessWidget {
  const StatistikSeite({super.key, required this.speicher});

  final Speicher speicher;

  static const _wochentage = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];

  int _maximum(Iterable<int> werte) => werte.fold<int>(0, (a, b) => a > b ? a : b);

  @override
  Widget build(BuildContext context) {
    final k = berechneKennzahlen(speicher.reservierungen, DateTime.now());
    final maxTag = _maximum(k.gaesteProTag.values);
    final maxStunde = _maximum(k.gaesteProStunde.values);
    final quote = (k.noShowQuote * 100).round();

    return Scaffold(
      appBar: AppBar(title: const Text('Statistik')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Zahl(wert: '${k.gesamt}', text: 'Gesamt'),
              for (final s in Status.values)
                _Zahl(wert: '${k.proStatus[s]}', text: s.text),
              _Zahl(wert: '$quote %', text: 'No-Show-Quote'),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Gäste in den nächsten 7 Tagen',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          ...k.gaesteProTag.entries.map((e) {
            final tag = _wochentage[e.key.weekday - 1];
            return _Balken(
              beschriftung: '$tag ${e.key.day.toString().padLeft(2, '0')}.${e.key.month.toString().padLeft(2, '0')}.',
              wert: e.value,
              maximum: maxTag,
            );
          }),
          const SizedBox(height: 24),
          Text(
            'Beliebte Uhrzeiten (Gäste)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          ...k.gaesteProStunde.entries.map(
            (e) => _Balken(
              beschriftung: '${e.key.toString().padLeft(2, '0')}:00',
              wert: e.value,
              maximum: maxStunde,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Die No-Show-Quote zählt nur Reservierungen, die als „Eingecheckt“ oder „Nicht erschienen“ markiert sind.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _Zahl extends StatelessWidget {
  const _Zahl({required this.wert, required this.text});

  final String wert;
  final String text;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 108,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            children: [
              Text(wert, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(
                text,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Balken extends StatelessWidget {
  const _Balken({required this.beschriftung, required this.wert, required this.maximum});

  final String beschriftung;
  final int wert;
  final int maximum;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 84, child: Text(beschriftung)),
          Expanded(
            child: LinearProgressIndicator(
              value: maximum == 0 ? 0 : wert / maximum,
              minHeight: 10,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          SizedBox(width: 36, child: Text('$wert', textAlign: TextAlign.right)),
        ],
      ),
    );
  }
}
