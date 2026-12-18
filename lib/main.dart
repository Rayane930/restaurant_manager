import 'package:flutter/material.dart';

import 'seiten/reservierungen_seite.dart';
import 'seiten/speisekarte_seite.dart';
import 'seiten/statistik_seite.dart';
import 'seiten/tische_seite.dart';
import 'speicher.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final speicher = Speicher();
  await speicher.laden();
  runApp(RestaurantApp(speicher: speicher));
}

class RestaurantApp extends StatelessWidget {
  const RestaurantApp({super.key, required this.speicher});

  final Speicher speicher;

  ThemeData _theme(Brightness helligkeit) => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8C2F39),
          brightness: helligkeit,
        ),
        useMaterial3: true,
      );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Restaurant Manager',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: Startseite(speicher: speicher),
    );
  }
}

class Startseite extends StatefulWidget {
  const Startseite({super.key, required this.speicher});

  final Speicher speicher;

  @override
  State<Startseite> createState() => _StartseiteState();
}

class _StartseiteState extends State<Startseite> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.speicher,
      builder: (context, _) {
        final seiten = <Widget>[
          ReservierungenSeite(speicher: widget.speicher),
          TischeSeite(speicher: widget.speicher),
          SpeisekarteSeite(speicher: widget.speicher),
          StatistikSeite(speicher: widget.speicher),
        ];
        return Scaffold(
          body: seiten[_index],
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.event_note_outlined),
                selectedIcon: Icon(Icons.event_note),
                label: 'Reservierungen',
              ),
              NavigationDestination(
                icon: Icon(Icons.table_restaurant_outlined),
                selectedIcon: Icon(Icons.table_restaurant),
                label: 'Tische',
              ),
              NavigationDestination(
                icon: Icon(Icons.restaurant_menu_outlined),
                selectedIcon: Icon(Icons.restaurant_menu),
                label: 'Speisekarte',
              ),
              NavigationDestination(
                icon: Icon(Icons.bar_chart_outlined),
                selectedIcon: Icon(Icons.bar_chart),
                label: 'Statistik',
              ),
            ],
          ),
        );
      },
    );
  }
}
