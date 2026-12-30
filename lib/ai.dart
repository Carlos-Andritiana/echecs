import 'package:chess/chess.dart' as ch;

const _values = {'p': 100, 'n': 320, 'b': 330, 'r': 500, 'q': 900, 'k': 0};

/// Alpha-bêta (negamax), exécuté dans un isolate via compute().
Map<String, String>? bestMove(String fen) {
  final game = ch.Chess.fromFEN(fen);
  final moves = game.generate_moves()..shuffle();
  ch.Move? best;
  var alpha = -1000000;
  for (final m in moves) {
    game.make_move(m);
    final score = -_search(game, 2, -1000000, -alpha);
    game.undo_move();
    if (score > alpha) {
      alpha = score;
      best = m;
    }
  }
  if (best == null) return null;
  return {'from': best.fromAlgebraic, 'to': best.toAlgebraic, 'promotion': 'q'};
}

int _search(ch.Chess game, int depth, int alpha, int beta) {
  if (depth == 0) return _evaluate(game);
  final moves = game.generate_moves();
  if (moves.isEmpty) return game.in_check ? -100000 - depth : 0;
  moves.sort((a, b) => (b.captured == null ? 0 : 1) - (a.captured == null ? 0 : 1));
  for (final m in moves) {
    game.make_move(m);
    final score = -_search(game, depth - 1, -beta, -alpha);
    game.undo_move();
    if (score >= beta) return beta;
    if (score > alpha) alpha = score;
  }
  return alpha;
}

int _evaluate(ch.Chess game) {
  var total = 0;
  for (var r = 0; r < 8; r++) {
    for (var f = 0; f < 8; f++) {
      final p = game.get('${'abcdefgh'[f]}${r + 1}');
      if (p == null) continue;
      final type = p.type.toString();
      var v = _values[type]!;
      if (type != 'k') v += 14 - ((2 * f - 7).abs() + (2 * r - 7).abs());
      total += p.color == game.turn ? v : -v;
    }
  }
  return total;
}
