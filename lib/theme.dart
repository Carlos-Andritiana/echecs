import 'package:flutter/material.dart';

const gold = Color(0xFFE9B949);
const background = BoxDecoration(
    gradient: RadialGradient(
        radius: 1.1, colors: [Color(0xFF1F4E5F), Color(0xFF0A141F)]));
const wood = BoxDecoration(
  gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF4A2C1D), Color(0xFF7A4A2B), Color(0xFF4A2C1D)]),
  border: Border(bottom: BorderSide(color: gold, width: 4)),
);

class ChessPage extends StatelessWidget {
  final String title;
  final Widget child;
  const ChessPage({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: DecoratedBox(
          decoration: background,
          child: Column(children: [
            Container(
              decoration: wood,
              padding: EdgeInsets.fromLTRB(
                  8, MediaQuery.of(context).padding.top + 12, 8, 14),
              child: Row(children: [
                SizedBox(
                    width: 48,
                    child: Navigator.canPop(context)
                        ? const BackButton(color: gold)
                        : null),
                Expanded(
                    child: Text(title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: gold,
                            fontSize: 22,
                            fontWeight: FontWeight.w900))),
                const SizedBox(width: 48),
              ]),
            ),
            Expanded(child: SafeArea(top: false, child: child)),
          ]),
        ),
      );
}
