import 'package:flutter/material.dart';

import '../dialoge.dart';
import '../models.dart';
import '../speicher.dart';
import 'reservierung_formular.dart';

class ReservierungenSeite extends StatelessWidget {
  const ReservierungenSeite({super.key, required this.speicher});

  final Speicher speicher;

  Future<void> _formularOeffnen(BuildContext context, [Reservierung? alt]) async {
    final ergebnis = await Navigator.push<Reservierung>(
      context,
      MaterialPageRoute(
        builder: (_) => ReservierungFormular(speicher: speicher, alt: alt),
      ),
    );
    if (ergebnis != null) {
      await speicher.reservierungSpeichern(ergebnis);
    }
  }

  Color _farbe(Status status, ColorScheme farben) => switch (status) {
        Status.bestaetigt => farben.primary,
        Status.eingecheckt => Colors.green.shade700,
        Status.nichtErschienen => farben.error,
        Status.storniert => farben.outline,
      };

  Future<void> _aktion(BuildContext context, Reservierung r, String wert) async {
    switch (wert) {
      case 'einchecken':
        await speicher.statusSetzen(r.id, Status.eingecheckt);
      case 'nichterschienen':
        await speicher.statusSetzen(r.id, Status.nichtErschienen);
      case 'stornieren':
        final ok = await bestaetigen(
          context,
          titel: 'Reservierung stornieren?',
          text: '${r.name}, ${datumText(r.zeit)} um ${zeitText(r.zeit)} Uhr',
          knopf: 'Stornieren',
        );
        if (ok) await speicher.statusSetzen(r.id, Status.storniert);
      case 'loeschen':
        final ok = await bestaetigen(
          context,
          titel: 'Reservierung löschen?',
          text: 'Die Reservierung von ${r.name} wird dauerhaft gelöscht.',
          knopf: 'Löschen',
        );
        if (ok) await speicher.reservierungLoeschen(r.id);
    }
  }

  Widget _karte(BuildContext context, Reservierung r) {
    final farben = Theme.of(context).colorScheme;
    final tisch = speicher.tischMitId(r.tischId);
    final statusFarbe = _farbe(r.status, farben);

    var details = '${datumText(r.zeit)} um ${zeitText(r.zeit)} Uhr'
        ' · ${tisch == null ? 'kein Tisch' : 'Tisch ${tisch.nummer}'}\n${r.telefon}';
    if (r.notiz.isNotEmpty) {
      details = '$details\n${r.notiz}';
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        onTap: () => _formularOeffnen(context, r),
        isThreeLine: true,
        leading: CircleAvatar(child: Text('${r.personen}')),
        title: Row(
          children: [
            Flexible(child: Text(r.name, overflow: TextOverflow.ellipsis)),
            const SizedBox(width: 8),
            Text(
              r.status.text,
              style: TextStyle(
                color: statusFarbe,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        subtitle: Text(details),
        trailing: PopupMenuButton<String>(
          onSelected: (wert) => _aktion(context, r, wert),
          itemBuilder: (_) => [
            if (r.status == Status.bestaetigt)
              const PopupMenuItem(value: 'einchecken', child: Text('Einchecken')),
            if (r.status == Status.bestaetigt)
              const PopupMenuItem(
                value: 'nichterschienen',
                child: Text('Nicht erschienen'),
              ),
            if (r.status.aktiv)
              const PopupMenuItem(value: 'stornieren', child: Text('Stornieren')),
            const PopupMenuItem(value: 'loeschen', child: Text('Löschen')),
          ],
        ),
      ),
    );
  }

  Widget _liste(
    BuildContext context,
    List<Reservierung> eintraege,
    String leerText, {
    String? kopf,
  }) {
    return ListView(
      padding: const EdgeInsets.only(top: 8, bottom: 88),
      children: [
        if (kopf != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(kopf, style: Theme.of(context).textTheme.titleSmall),
          ),
        if (eintraege.isEmpty)
          Padding(
            padding: const EdgeInsets.all(32),
            child: Center(child: Text(leerText, textAlign: TextAlign.center)),
          ),
        ...eintraege.map((r) => _karte(context, r)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final jetzt = DateTime.now();
    final alle = speicher.reservierungen;
    final bevorstehend = alle.where((r) => !r.beendet(jetzt)).toList();
    final verlauf = alle.where((r) => r.beendet(jetzt)).toList().reversed.toList();

    final heute = alle.where((r) =>
        r.status.aktiv &&
        r.zeit.year == jetzt.year &&
        r.zeit.month == jetzt.month &&
        r.zeit.day == jetzt.day);
    final gaesteHeute = heute.fold<int>(0, (summe, r) => summe + r.personen);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Reservierungen'),
          bottom: const TabBar(
            tabs: [Tab(text: 'Bevorstehend'), Tab(text: 'Verlauf')],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _formularOeffnen(context),
          icon: const Icon(Icons.add),
          label: const Text('Reservierung'),
        ),
        body: TabBarView(
          children: [
            _liste(
              context,
              bevorstehend,
              'Keine Reservierungen.\nTippe auf „Reservierung“.',
              kopf: 'Heute: ${heute.length} Reservierungen, $gaesteHeute Gäste',
            ),
            _liste(context, verlauf, 'Noch kein Verlauf.'),
          ],
        ),
      ),
    );
  }
}
