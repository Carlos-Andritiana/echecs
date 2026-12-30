import 'dart:math';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'game_screen.dart';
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
  final code = TextEditingController();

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
                  borderRadius: BorderRadius.circular(16),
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

  Future<void> join() async {
    if (supabaseUrl.isEmpty) return error('Configurez Supabase dans main.dart');
    final id = code.text.trim();
    try {
      final rows = await Supabase.instance.client
          .from('games')
          .update({'black_joined': true})
          .eq('id', id)
          .eq('black_joined', false)
          .select();
      if (!mounted) return;
      rows.isEmpty ? error('Partie introuvable ou complète') : open(id, false);
    } catch (e) {
      error('Erreur : $e');
    }
  }

  @override
  Widget build(BuildContext context) => ChessPage(
        title: 'ROI D’OR',
        child: ListView(padding: const EdgeInsets.all(32), children: [
          const Text('♚♛',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 96, color: gold)),
          const Text('CHOISIS TON MODE',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w900)),
          const SizedBox(height: 24),
          button(Icons.smart_toy, 'JOUER VS ORDINATEUR',
              const Color(0xFF3C8D2F), () => open(null, true)),
          button(Icons.people, '2 JOUEURS', const Color(0xFF12708F),
              () => open(null, true, local: true)),
          button(Icons.add_circle, 'CRÉER EN LIGNE', const Color(0xFF12708F),
              create),
          TextField(
              controller: code,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                  labelText: 'Code de la partie',
                  labelStyle: TextStyle(color: Colors.white70))),
          const SizedBox(height: 10),
          button(Icons.login, 'REJOINDRE', const Color(0xFF12708F), join),
        ]),
      );
}
