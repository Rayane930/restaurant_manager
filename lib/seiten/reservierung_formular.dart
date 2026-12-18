import 'package:flutter/material.dart';

import '../logik.dart';
import '../models.dart';
import '../speicher.dart';

class ReservierungFormular extends StatefulWidget {
  const ReservierungFormular({super.key, required this.speicher, this.alt});

  final Speicher speicher;
  final Reservierung? alt;

  @override
  State<ReservierungFormular> createState() => _ReservierungFormularState();
}

class _ReservierungFormularState extends State<ReservierungFormular> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _telefon;
  late final TextEditingController _notiz;
  late int _personen;
  DateTime? _datum;
  TimeOfDay? _uhrzeit;
  String? _tischId;
  String? _fehler;

  @override
  void initState() {
    super.initState();
    final alt = widget.alt;
    _name = TextEditingController(text: alt?.name ?? '');
    _telefon = TextEditingController(text: alt?.telefon ?? '');
    _notiz = TextEditingController(text: alt?.notiz ?? '');
    _personen = alt?.personen ?? 2;
    _tischId = alt?.tischId;
    if (alt != null) {
      _datum = DateTime(alt.zeit.year, alt.zeit.month, alt.zeit.day);
      _uhrzeit = TimeOfDay(hour: alt.zeit.hour, minute: alt.zeit.minute);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _telefon.dispose();
    _notiz.dispose();
    super.dispose();
  }

  DateTime? get _zeit {
    final d = _datum;
    final u = _uhrzeit;
    if (d == null || u == null) return null;
    return DateTime(d.year, d.month, d.day, u.hour, u.minute);
  }

  List<Tisch> _freie(DateTime zeit) => freieTische(
        widget.speicher.tische,
        zeit,
        _personen,
        widget.speicher.reservierungen,
        ausser: widget.alt?.id,
      );

  Future<void> _datumWaehlen() async {
    final jetzt = DateTime.now();
    final heute = DateTime(jetzt.year, jetzt.month, jetzt.day);
    final erster = (_datum != null && _datum!.isBefore(heute)) ? _datum! : heute;
    final gewaehlt = await showDatePicker(
      context: context,
      initialDate: _datum ?? heute,
      firstDate: erster,
      lastDate: heute.add(const Duration(days: 365)),
    );
    if (gewaehlt != null) setState(() => _datum = gewaehlt);
  }

  Future<void> _uhrzeitWaehlen() async {
    final gewaehlt = await showTimePicker(
      context: context,
      initialTime: _uhrzeit ?? const TimeOfDay(hour: 19, minute: 0),
    );
    if (gewaehlt != null) setState(() => _uhrzeit = gewaehlt);
  }

  String? _pruefeZeit(DateTime zeit) {
    final minuten = zeit.hour * 60 + zeit.minute;
    if (minuten < oeffnung * 60 || minuten > schluss * 60) {
      return 'Reservierungen sind von $oeffnung:00 bis $schluss:00 Uhr möglich.';
    }
    if (widget.alt == null && zeit.isBefore(DateTime.now())) {
      return 'Die gewählte Zeit liegt in der Vergangenheit.';
    }
    if (widget.speicher.tische.isEmpty) {
      return 'Es gibt noch keine Tische. Bitte zuerst Tische anlegen.';
    }
    return null;
  }

  void _speichern() {
    final formularOk = _formKey.currentState!.validate();
    final zeit = _zeit;
    String? fehler;
    Tisch? tisch;

    if (zeit == null) {
      fehler = 'Bitte Datum und Uhrzeit wählen.';
    } else {
      fehler = _pruefeZeit(zeit);
      if (fehler == null) {
        final frei = _freie(zeit);
        if (frei.isEmpty) {
          fehler = 'Kein passender Tisch frei für $_personen Personen zu dieser Zeit.';
        } else {
          tisch = frei.where((t) => t.id == _tischId).firstOrNull ?? frei.first;
        }
      }
    }

    setState(() => _fehler = fehler);
    if (!formularOk || fehler != null || zeit == null || tisch == null) return;

    final alt = widget.alt;
    Navigator.pop(
      context,
      Reservierung(
        id: alt?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        name: _name.text.trim(),
        telefon: _telefon.text.trim(),
        personen: _personen,
        zeit: zeit,
        notiz: _notiz.text.trim(),
        tischId: tisch.id,
        status: alt?.status ?? Status.bestaetigt,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final farben = Theme.of(context).colorScheme;
    final neu = widget.alt == null;
    final zeit = _zeit;
    final frei = zeit == null ? <Tisch>[] : _freie(zeit);
    final tischWert = frei.any((t) => t.id == _tischId) ? _tischId : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(neu ? 'Neue Reservierung' : 'Reservierung bearbeiten'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Bitte einen Namen eingeben' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _telefon,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Telefon',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().length < 5)
                  ? 'Bitte eine Telefonnummer eingeben'
                  : null,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Expanded(child: Text('Personen')),
                IconButton(
                  onPressed: _personen > 1 ? () => setState(() => _personen--) : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('$_personen', style: Theme.of(context).textTheme.titleLarge),
                IconButton(
                  onPressed: _personen < 12 ? () => setState(() => _personen++) : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _datumWaehlen,
                    icon: const Icon(Icons.calendar_today),
                    label: Text(_datum == null ? 'Datum wählen' : datumText(_datum!)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _uhrzeitWaehlen,
                    icon: const Icon(Icons.access_time),
                    label: Text(
                      _uhrzeit == null
                          ? 'Uhrzeit wählen'
                          : '${_uhrzeit!.hour.toString().padLeft(2, '0')}:${_uhrzeit!.minute.toString().padLeft(2, '0')}',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            InputDecorator(
              decoration: InputDecoration(
                labelText: 'Tisch',
                border: const OutlineInputBorder(),
                helperText: zeit == null
                    ? 'Zuerst Datum und Uhrzeit wählen'
                    : (frei.isEmpty
                        ? 'Kein passender Tisch frei'
                        : '${frei.length} passende Tische frei'),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String?>(
                  isExpanded: true,
                  value: tischWert,
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Automatisch zuweisen'),
                    ),
                    ...frei.map(
                      (t) => DropdownMenuItem<String?>(
                        value: t.id,
                        child: Text('Tisch ${t.nummer} (${t.plaetze} Plätze)'),
                      ),
                    ),
                  ],
                  onChanged: zeit == null ? null : (v) => setState(() => _tischId = v),
                ),
              ),
            ),
            if (_fehler != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_fehler!, style: TextStyle(color: farben.error)),
              ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notiz,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Notiz (optional), z. B. Kinderstuhl',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _speichern, child: const Text('Speichern')),
          ],
        ),
      ),
    );
  }
}
