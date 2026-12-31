import 'dart:math';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'game_screen.dart';
import 'pieces.dart';
import 'theme.dart';

const supabaseUrl = ''; // à remplir pour le mode en ligne
const supabaseKey = ''; // clé "anon" publique

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (supabaseUrl.isNotEmpty) {
    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseKey);
  }
  runApp(const MaterialApp(title: 'Échecs', home: Menu()));
}

class Menu extends StatefulWidget {
  const Menu({super.key});
  @override
  State<Menu> createState() => _MenuState();
}

class _MenuState extends State<Menu> {
  void open(String? gameId, bool white, {bool local = false}) => Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) =>
              GameScreen(gameId: gameId, white: white, local: local)));

  Widget button(IconData icon, String label, Color color, VoidCallback onTap) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: FilledButton.icon(
          style: FilledButton.styleFrom(
              backgroundColor: color,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(62),
              elevation: 6,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                  side: const BorderSide(color: Colors.white24, width: 2))),
          icon: Icon(icon, size: 28),
          label: Text(label,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          onPressed: onTap,
        ),
      );

  void error(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> create() async {
    if (supabaseUrl.isEmpty) return error('Configurez Supabase dans main.dart');
    final id = '${100000 + Random().nextInt(900000)}';
    try {
      await Supabase.instance.client.from('games').insert({'id': id});
      if (mounted) open(id, true);
    } catch (e) {
      error('Erreur : $e');
    }
  }

  @override
  Widget build(BuildContext context) => ChessPage(
        title: '',
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      CustomPaint(
                          size: const Size(64, 80),
                          painter: PiecePainter('k', false, fit: true)),
                      const SizedBox(width: 14),
                      CustomPaint(
                          size: const Size(64, 80),
                          painter: PiecePainter('q', true, fit: true)),
                    ]),
                    const SizedBox(height: 8),
                    const Text('ÉCHECS',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 35,
                            fontFamily: 'EchecsBold')),
                    const SizedBox(height: 24),
                    button(Icons.smart_toy, 'SOLO', const Color(0xFFFFB000),
                        () => open(null, true)),
                    button(Icons.people, 'MULTIPLAYER', const Color(0xFFFFB000),
                        () => open(null, true, local: true)),
                    button(Icons.add_circle, 'MODE EN LIGNE',
                        const Color(0xFFFFB52E), create),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
