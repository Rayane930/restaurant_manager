import 'package:flutter/material.dart';

import '../dialoge.dart';
import '../logik.dart';
import '../models.dart';
import '../speicher.dart';

class TischeSeite extends StatelessWidget {
  const TischeSeite({super.key, required this.speicher});

  final Speicher speicher;

  Future<void> _bearbeiten(BuildContext context, [Tisch? alt]) async {
    final nummern = speicher.tische
        .where((t) => t.id != alt?.id)
        .map((t) => t.nummer)
        .toSet();
    final ergebnis = await showDialog<Object>(
      context: context,
      builder: (_) => _TischDialog(alt: alt, belegteNummern: nummern),
    );
    if (ergebnis == null) return;

    if (ergebnis is Tisch) {
      await speicher.tischSpeichern(ergebnis);
    } else if (ergebnis == DialogAktion.loeschen && alt != null) {
      final fehler = speicher.tischLoeschenFehler(alt.id, DateTime.now());
      if (!context.mounted) return;
      if (fehler != null) {
        meldung(context, fehler);
        return;
      }
      final ok = await bestaetigen(
        context,
        titel: 'Tisch löschen?',
        text: 'Tisch ${alt.nummer} wird dauerhaft gelöscht.',
        knopf: 'Löschen',
      );
      if (ok) await speicher.tischLoeschen(alt.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final farben = Theme.of(context).colorScheme;
    final jetzt = DateTime.now();
    final plaetzeGesamt = speicher.tische.fold<int>(0, (s, t) => s + t.plaetze);

    return Scaffold(
      appBar: AppBar(title: const Text('Tische')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bearbeiten(context),
        icon: const Icon(Icons.add),
        label: const Text('Tisch'),
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: 8, bottom: 88),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(
              '${speicher.tische.length} Tische, $plaetzeGesamt Plätze',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          if (speicher.tische.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: Text('Noch keine Tische angelegt.')),
            ),
          ...speicher.tische.map((t) {
            final belegt = tischBelegtJetzt(t, speicher.reservierungen, jetzt);
            final heute = speicher.reservierungen.where((r) =>
                r.tischId == t.id &&
                r.status.aktiv &&
                r.zeit.year == jetzt.year &&
                r.zeit.month == jetzt.month &&
                r.zeit.day == jetzt.day);
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: ListTile(
                onTap: () => _bearbeiten(context, t),
                leading: CircleAvatar(child: Text('${t.nummer}')),
                title: Text('Tisch ${t.nummer}'),
                subtitle: Text('${t.plaetze} Plätze · heute ${heute.length} Reservierungen'),
                trailing: Text(
                  belegt ? 'Belegt' : 'Frei',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: belegt ? farben.error : Colors.green.shade700,
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _TischDialog extends StatefulWidget {
  const _TischDialog({this.alt, required this.belegteNummern});

  final Tisch? alt;
  final Set<int> belegteNummern;

  @override
  State<_TischDialog> createState() => _TischDialogState();
}

class _TischDialogState extends State<_TischDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nummer;
  late final TextEditingController _plaetze;

  @override
  void initState() {
    super.initState();
    _nummer = TextEditingController(text: widget.alt?.nummer.toString() ?? '');
    _plaetze = TextEditingController(text: widget.alt?.plaetze.toString() ?? '');
  }

  @override
  void dispose() {
    _nummer.dispose();
    _plaetze.dispose();
    super.dispose();
  }

  void _speichern() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Tisch(
        id: widget.alt?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        nummer: int.parse(_nummer.text.trim()),
        plaetze: int.parse(_plaetze.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final neu = widget.alt == null;
    return AlertDialog(
      title: Text(neu ? 'Neuer Tisch' : 'Tisch bearbeiten'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nummer,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Tischnummer'),
              validator: (v) {
                final zahl = int.tryParse((v ?? '').trim());
                if (zahl == null || zahl < 1) return 'Bitte eine Nummer ab 1 eingeben';
                if (widget.belegteNummern.contains(zahl)) {
                  return 'Diese Nummer gibt es schon';
                }
                return null;
              },
            ),
            TextFormField(
              controller: _plaetze,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Plätze'),
              validator: (v) {
                final zahl = int.tryParse((v ?? '').trim());
                if (zahl == null || zahl < 1 || zahl > 20) {
                  return 'Bitte 1 bis 20 eingeben';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        if (!neu)
          TextButton(
            onPressed: () => Navigator.pop(context, DialogAktion.loeschen),
            child: const Text('Löschen'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Abbrechen'),
        ),
        FilledButton(onPressed: _speichern, child: const Text('Speichern')),
      ],
    );
  }
}
