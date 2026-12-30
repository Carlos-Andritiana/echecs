import 'dart:async';
import 'package:chess/chess.dart' as ch;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'ai.dart';
import 'theme.dart';
import 'pieces.dart';

const turnSeconds = 15;

class GameScreen extends StatefulWidget {
  final String? gameId; // null = contre l'IA
  final bool white, local;
  const GameScreen(
      {super.key, this.gameId, required this.white, this.local = false});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  var game = ch.Chess();
  List<String> history = [];
  String? selected, result;
  int left = turnSeconds;
  late DateTime deadline;
  bool ready = false, sending = false;
  Timer? timer;
  StreamSubscription? sub;
  final positions = <String, int>{};
  Map<String, String>? hint;
  int hints = 4, version = 0;

  bool get vsAi => !online && !widget.local;

  bool get online => widget.gameId != null;
  bool get myTurn =>
      widget.local || (game.turn == ch.Color.WHITE) == widget.white;
  SupabaseQueryBuilder get table => Supabase.instance.client.from('games');

  @override
  void initState() {
    super.initState();
    resetClock();
    ready = !online;
    timer = Timer.periodic(const Duration(milliseconds: 250), (_) => tick());
    if (online) {
      sub = table.stream(primaryKey: ['id']).eq('id', widget.gameId!).listen(sync);
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    sub?.cancel();
    super.dispose();
  }

  void resetClock() {
    left = turnSeconds;
    deadline = DateTime.now().add(const Duration(seconds: turnSeconds));
  }

  void sync(List<Map<String, dynamic>> rows) {
    if (rows.isEmpty || !mounted) return;
    final row = rows.first;
    final moves = (row['moves'] as String).split(' ')..remove('');
    setState(() {
      if (!ready && row['black_joined'] == true) {
        ready = true;
        resetClock();
      }
      if (moves.length > history.length) {
        for (final m in moves.skip(history.length)) {
          apply(m);
        }
      }
          });
  }

  /// '--' = temps écoulé : le tour passe sans jouer.
  void apply(String m) {
    if (m == '--') {
      game.turn =
          game.turn == ch.Color.WHITE ? ch.Color.BLACK : ch.Color.WHITE;
      game.ep_square = -1;
    } else {
      final ok = game.move({
        'from': m.substring(0, 2),
        'to': m.substring(2, 4),
        'promotion': m.length > 4 ? m[4] : 'q',
      });
      if (!ok) return;
    }
    history.add(m);
    version++;
    selected = null;
    hint = null;
    resetClock();
    final key = game.fen.split(' ').take(4).join(' ');
    final seen = m == '--' ? 0 : positions[key] = (positions[key] ?? 0) + 1;
    if (game.in_checkmate) {
      result =
          'Échec et mat : les ${game.turn == ch.Color.WHITE ? 'noirs' : 'blancs'} gagnent';
    } else if (game.in_stalemate) {
      result = 'Pat : partie nulle';
    } else if (game.insufficient_material) {
      result = 'Nulle : matériel insuffisant';
    } else if (seen >= 3) {
      result = 'Nulle : triple répétition';
    } else if (game.half_moves >= 100) {
      result = 'Nulle : règle des 50 coups';
    }
  }

  void rebuild(List<String> moves) {
    game = ch.Chess();
    history = [];
    positions.clear();
    result = null;
    version++;
    selected = null;
    hint = null;
    resetClock();
    for (final m in moves) {
      apply(m);
    }
  }

  void tick() {
    if (!ready || result != null) return;
    final ms = deadline.difference(DateTime.now()).inMilliseconds;
    setState(() => left = (ms / 1000).ceil().clamp(0, turnSeconds));
    // En ligne : 3 s de marge avant d'agir à la place de l'adversaire.
    if (ms > (online && !myTurn ? -3000 : 0) || sending) return;
    var token = '--';
    // En échec, passer est illégal : un coup légal est joué au hasard.
    if (game.in_check) {
      final m = (game.generate_moves()..shuffle()).first;
      token = '${m.fromAlgebraic}${m.toAlgebraic}q';
    }
    play(token);
  }

  Future<void> aiTurn() async {
    final v = version;
    await Future.delayed(const Duration(milliseconds: 300));
    final reply = await compute(bestMove, game.fen);
    if (!mounted || v != version || result != null || reply == null) return;
    setState(() => apply('${reply['from']}${reply['to']}q'));
  }

  Future<void> play(String m) async {
    if (!online) {
      setState(() => apply(m));
      if (vsAi && result == null && !myTurn) await aiTurn();
      return;
    }
    sending = true;
    final before = history.join(' ');
    final count = history.length;
    try {
      final rows = await table
          .update({'moves': [...history, m].join(' ')})
          .eq('id', widget.gameId!)
          .eq('moves', before)
          .select();
      if (mounted && rows.isNotEmpty && history.length == count) {
        setState(() => apply(m));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Coup non envoyé')));
      }
    } finally {
      sending = false;
    }
  }

  void restart() {
    setState(() {
      hints = 4;
      rebuild([]);
    });
  }

  void undo() {
    if (history.isEmpty) return;
    final moves = [...history]..removeLast();
    // Contre l'IA, on revient au tour des blancs.
    if (vsAi && moves.length.isOdd) moves.removeLast();
    setState(() => rebuild(moves));
  }

  Future<void> showHint() async {
    if (hints == 0 || !myTurn || result != null) return;
    final v = version;
    final h = await compute(bestMove, game.fen);
    if (!mounted || v != version || h == null) return;
    setState(() {
      hints--;
      hint = h;
    });
  }

  Future<void> tap(String sq) async {
    if (!ready || result != null || !myTurn || sending) return;
    final from = selected;
    final v = version;
    if (from != null && targets.contains(sq)) {
      var promo = 'q';
      final piece = game.get(from)!;
      if (piece.type.toString() == 'p' && (sq[1] == '1' || sq[1] == '8')) {
        final choice = await showDialog<String>(
          context: context,
          builder: (c) => SimpleDialog(title: const Text('Promotion'), children: [
            for (final e in {'q': 'Dame', 'r': 'Tour', 'b': 'Fou', 'n': 'Cavalier'}.entries)
              SimpleDialogOption(
                  onPressed: () => Navigator.pop(c, e.key), child: Text(e.value)),
          ]),
        );
        if (choice == null || !mounted || v != version) return;
        promo = choice;
      }
      setState(() => selected = null);
      await play('$from$sq$promo');
    } else {
      setState(() => selected = game.get(sq)?.color == game.turn ? sq : null);
    }
  }

  Set<String> get targets => {
        for (final m in game.generate_moves())
          if (m.fromAlgebraic == selected) m.toAlgebraic
      };

  Widget square(int i, Set<String> moves) {
    final index = widget.white ? i : 63 - i;
    final row = index ~/ 8, col = index % 8;
    final sq = '${'abcdefgh'[col]}${8 - row}';
    final p = game.get(sq);
    final type = p?.type.toString();
    var color = (row + col).isEven ? const Color(0xFFF3E3C3) : const Color(0xFF5A3825);
    if (sq == selected) color = Colors.amber;
    if (sq == hint?['from'] || sq == hint?['to']) color = Colors.lightGreen;
    if (type == 'k' && p!.color == game.turn && game.in_check) color = Colors.redAccent;
    return GestureDetector(
      onTap: () => tap(sq),
      child: Container(
        color: color,
        foregroundDecoration: moves.contains(sq)
            ? BoxDecoration(border: Border.all(color: Colors.blue, width: 3))
            : null,
        child: p == null
            ? null
            : CustomPaint(
                size: Size.infinite,
                painter: PiecePainter(type!, p.color == ch.Color.WHITE)),
      ),
    );
  }

  Widget action(IconData icon, String label, VoidCallback? onTap) =>
      Column(mainAxisSize: MainAxisSize.min, children: [
        IconButton.filled(
            onPressed: onTap,
            iconSize: 30,
            padding: const EdgeInsets.all(14),
            style: IconButton.styleFrom(
                backgroundColor: const Color(0xFF7A4A2B),
                foregroundColor: gold,
                disabledBackgroundColor: const Color(0xFF3A2A20),
                side: const BorderSide(color: gold, width: 2)),
            icon: Icon(icon)),
        Text(label,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w800)),
      ]);

  @override
  Widget build(BuildContext context) {
    final moves = targets;
    final turn = game.turn == ch.Color.WHITE ? 'Blancs' : 'Noirs';
    final status = result ??
        (!ready ? 'En attente d’un adversaire…' : '$turn : $left s');
    return ChessPage(
      title: online
          ? 'PARTIE ${widget.gameId}'
          : (vsAi ? 'VS ORDINATEUR' : '2 JOUEURS'),
      child: Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
        Text(status,
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800)),
        LinearProgressIndicator(value: left / turnSeconds, color: gold),
        Flexible(
          child: AspectRatio(
            aspectRatio: 1,
            child: Container(
              padding: const EdgeInsets.all(8),
              color: const Color(0xFF6B3F22),
              child: GridView.count(
                crossAxisCount: 8,
                clipBehavior: Clip.none,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                children: [for (var i = 0; i < 64; i++) square(i, moves)],
              ),
            ),
          ),
        ),
        if (!online)
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            action(Icons.refresh, 'RESTART', restart),
            action(Icons.undo, 'ANNULER', history.isEmpty ? null : undo),
            action(Icons.lightbulb, 'INDICE ($hints)',
                hints == 0 ? null : showHint),
          ]),
      ]),
    );
  }
}
