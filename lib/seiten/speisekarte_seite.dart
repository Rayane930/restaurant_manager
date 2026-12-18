import 'package:flutter/material.dart';

import '../dialoge.dart';
import '../models.dart';
import '../speicher.dart';

class SpeisekarteSeite extends StatelessWidget {
  const SpeisekarteSeite({super.key, required this.speicher});

  final Speicher speicher;

  Future<void> _bearbeiten(BuildContext context, [Gericht? alt]) async {
    final ergebnis = await showDialog<Object>(
      context: context,
      builder: (_) => _GerichtDialog(alt: alt),
    );
    if (ergebnis == null) return;

    if (ergebnis is Gericht) {
      await speicher.gerichtSpeichern(ergebnis);
    } else if (ergebnis == DialogAktion.loeschen && alt != null) {
      if (!context.mounted) return;
      final ok = await bestaetigen(
        context,
        titel: 'Gericht löschen?',
        text: "'${alt.name}' wird dauerhaft gelöscht.",
        knopf: 'Löschen',
      );
      if (ok) await speicher.gerichtLoeschen(alt.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final farben = Theme.of(context).colorScheme;
    final eintraege = <Widget>[];

    for (final kategorie in kategorien) {
      final gerichte = speicher.gerichte.where((g) => g.kategorie == kategorie).toList()
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      if (gerichte.isEmpty) continue;

      eintraege.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(
            kategorie,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: farben.primary,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
      );
      for (final g in gerichte) {
        final grau = g.verfuegbar ? null : farben.outline;
        eintraege.add(
          ListTile(
            onTap: () => _bearbeiten(context, g),
            title: Text(
              g.name,
              style: TextStyle(
                color: grau,
                decoration: g.verfuegbar ? null : TextDecoration.lineThrough,
              ),
            ),
            subtitle: Text(
              g.beschreibung.isEmpty
                  ? preisText(g.preis)
                  : '${preisText(g.preis)} · ${g.beschreibung}',
              style: TextStyle(color: grau),
            ),
            trailing: Switch(
              value: g.verfuegbar,
              onChanged: (wert) =>
                  speicher.gerichtSpeichern(g.mitVerfuegbarkeit(wert)),
            ),
          ),
        );
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Speisekarte')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bearbeiten(context),
        icon: const Icon(Icons.add),
        label: const Text('Gericht'),
      ),
      body: eintraege.isEmpty
          ? const Center(child: Text('Noch keine Gerichte angelegt.'))
          : ListView(
              padding: const EdgeInsets.only(bottom: 88),
              children: eintraege,
            ),
    );
  }
}

class _GerichtDialog extends StatefulWidget {
  const _GerichtDialog({this.alt});

  final Gericht? alt;

  @override
  State<_GerichtDialog> createState() => _GerichtDialogState();
}

class _GerichtDialogState extends State<_GerichtDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _preis;
  late final TextEditingController _beschreibung;
  late String _kategorie;

  @override
  void initState() {
    super.initState();
    final alt = widget.alt;
    _name = TextEditingController(text: alt?.name ?? '');
    _preis = TextEditingController(
      text: alt == null ? '' : alt.preis.toStringAsFixed(2).replaceAll('.', ','),
    );
    _beschreibung = TextEditingController(text: alt?.beschreibung ?? '');
    _kategorie = alt?.kategorie ?? kategorien.first;
  }

  @override
  void dispose() {
    _name.dispose();
    _preis.dispose();
    _beschreibung.dispose();
    super.dispose();
  }

  double? _preisLesen(String? text) =>
      double.tryParse((text ?? '').trim().replaceAll(',', '.'));

  void _speichern() {
    if (!_formKey.currentState!.validate()) return;
    final alt = widget.alt;
    Navigator.pop(
      context,
      Gericht(
        id: alt?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        name: _name.text.trim(),
        kategorie: _kategorie,
        preis: _preisLesen(_preis.text)!,
        beschreibung: _beschreibung.text.trim(),
        verfuegbar: alt?.verfuegbar ?? true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final neu = widget.alt == null;
    return AlertDialog(
      title: Text(neu ? 'Neues Gericht' : 'Gericht bearbeiten'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Bitte einen Namen eingeben' : null,
              ),
              const SizedBox(height: 12),
              InputDecorator(
                decoration: const InputDecoration(labelText: 'Kategorie'),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _kategorie,
                    items: kategorien
                        .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _kategorie = v);
                    },
                  ),
                ),
              ),
              TextFormField(
                controller: _preis,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Preis (EUR)'),
                validator: (v) {
                  final preis = _preisLesen(v);
                  if (preis == null || preis < 0) return 'Bitte einen gültigen Preis eingeben';
                  return null;
                },
              ),
              TextFormField(
                controller: _beschreibung,
                decoration: const InputDecoration(labelText: 'Beschreibung (optional)'),
              ),
            ],
          ),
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
