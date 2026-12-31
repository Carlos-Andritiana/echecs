import 'package:flutter/material.dart';

const gold = Color(0xFFE9B949);
const background = BoxDecoration(
    image: DecorationImage(
        image: AssetImage('asset/background.jpg'), fit: BoxFit.cover));

class ChessPage extends StatelessWidget {
  final String? title;
  final Widget child;
  const ChessPage({super.key, this.title, required this.child});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: DecoratedBox(
          decoration: background,
          child: Column(children: [
            Container(
              padding: EdgeInsets.fromLTRB(
                  8, MediaQuery.of(context).padding.top + 12, 8, 14),
              child: Row(children: [
                SizedBox(
                    width: 48,
                    child: Navigator.canPop(context)
                        ? const BackButton(color: gold)
                        : null),
                Expanded(
                    child: title == null || title!.isEmpty
                        ? const SizedBox.shrink()
                        : Text(title!,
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
