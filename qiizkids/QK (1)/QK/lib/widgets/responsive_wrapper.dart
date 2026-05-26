import 'package:flutter/material.dart';
import '../core/theme.dart';

class ResponsiveWrapper extends StatelessWidget {
  final Widget child;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final Color? backgroundColor;

  const ResponsiveWrapper({
    super.key,
    required this.child,
    this.appBar,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 650;

    if (!isDesktop) {
      return Scaffold(
        backgroundColor: backgroundColor ?? QKColors.cream,
        appBar: appBar,
        body: child,
        bottomNavigationBar: bottomNavigationBar,
        floatingActionButton: floatingActionButton,
      );
    }

    return Scaffold(
      backgroundColor: QKColors.creamDark, // Fondo exterior de la pantalla de escritorio
      body: Stack(
        children: [
          // Decoración opcional para el fondo exterior
          Positioned(
            left: 50,
            top: 100,
            child: Opacity(
              opacity: 0.05,
              child: Text(
                'QuizKidz 🦆',
                style: TextStyle(
                  fontSize: 72,
                  fontWeight: FontWeight.w900,
                  color: QKColors.brown,
                ),
              ),
            ),
          ),
          Positioned(
            right: 80,
            bottom: 120,
            child: Opacity(
              opacity: 0.05,
              child: Text(
                '🧠✨🏆',
                style: TextStyle(
                  fontSize: 96,
                  color: QKColors.brown,
                ),
              ),
            ),
          ),
          Center(
            child: Container(
              width: 550, // Ancho ideal para visualización móvil/tablet en escritorio
              height: double.infinity,
              decoration: BoxDecoration(
                color: backgroundColor ?? QKColors.cream,
                boxShadow: [
                  BoxShadow(
                    color: QKColors.brownDark.withValues(alpha: 0.15),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Scaffold(
                backgroundColor: backgroundColor ?? QKColors.cream,
                appBar: appBar,
                body: child,
                bottomNavigationBar: bottomNavigationBar,
                floatingActionButton: floatingActionButton,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
