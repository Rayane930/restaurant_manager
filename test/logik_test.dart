import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_manager/logik.dart';
import 'package:restaurant_manager/models.dart';

void main() {
  final zeit = DateTime(2030, 5, 20, 19, 0);
  const klein = Tisch(id: 'a', nummer: 1, plaetze: 2);
  const mittel = Tisch(id: 'b', nummer: 2, plaetze: 4);
  const gross = Tisch(id: 'c', nummer: 3, plaetze: 8);

  Reservierung bauen(
    String id,
    String tischId,
    DateTime z, {
    int personen = 2,
    Status status = Status.bestaetigt,
  }) =>
      Reservierung(
        id: id,
        name: 'Test',
        telefon: '0123456',
        personen: personen,
        zeit: z,
        tischId: tischId,
        status: status,
      );

  test('JSON hin und zurück', () {
    final r = bauen('1', 'a', zeit, personen: 3, status: Status.eingecheckt);
    final b = Reservierung.fromJson(r.toJson());
    expect(b.id, '1');
    expect(b.personen, 3);
    expect(b.zeit, zeit);
    expect(b.tischId, 'a');
    expect(b.status, Status.eingecheckt);
  });

  test('Überschneidung bei weniger als 2 Stunden Abstand', () {
    expect(ueberschneidung(zeit, zeit.add(const Duration(hours: 1))), true);
    expect(ueberschneidung(zeit, zeit.add(const Duration(hours: 2))), false);
    expect(ueberschneidung(zeit, zeit.subtract(const Duration(hours: 3))), false);
  });

  test('Tisch ist nicht frei bei aktiver Reservierung im Zeitfenster', () {
    final alle = [bauen('1', 'a', zeit)];
    expect(tischFrei(klein, zeit.add(const Duration(hours: 1)), alle), false);
    expect(tischFrei(klein, zeit.add(const Duration(hours: 2)), alle), true);
    expect(tischFrei(mittel, zeit, alle), true);
  });

  test('Stornierte Reservierung blockiert den Tisch nicht', () {
    final alle = [bauen('1', 'a', zeit, status: Status.storniert)];
    expect(tischFrei(klein, zeit, alle), true);
  });

  test('Beim Bearbeiten blockiert sich die Reservierung nicht selbst', () {
    final alle = [bauen('1', 'a', zeit)];
    expect(tischFrei(klein, zeit, alle, ausser: '1'), true);
  });

  test('freieTische: genug Plätze, kleinster Tisch zuerst', () {
    const tische = [gross, mittel, klein];
    final frei = freieTische(tische, zeit, 3, []);
    expect(frei.map((t) => t.id).toList(), ['b', 'c']);
  });

  test('freieTische ist leer, wenn kein Tisch groß genug ist', () {
    expect(freieTische(const [klein, mittel], zeit, 6, []), isEmpty);
  });

  test('Kennzahlen: No-Show-Quote und Status', () {
    final jetzt = DateTime(2030, 5, 20, 12, 0);
    final liste = [
      bauen('1', 'a', zeit, status: Status.eingecheckt),
      bauen('2', 'b', zeit, status: Status.eingecheckt),
      bauen('3', 'c', zeit, status: Status.eingecheckt),
      bauen('4', 'a', zeit.add(const Duration(hours: 3)), status: Status.nichtErschienen),
      bauen('5', 'b', zeit, status: Status.storniert),
    ];
    final k = berechneKennzahlen(liste, jetzt);
    expect(k.gesamt, 5);
    expect(k.proStatus[Status.eingecheckt], 3);
    expect(k.noShowQuote, closeTo(0.25, 0.0001));
    expect(k.gaesteProStunde[19], 6);
    expect(k.gaesteProTag[DateTime(2030, 5, 20)], 6);
  });
}
