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
    final isUltraWide = size.width > 1200;

    if (!isUltraWide) {
      return Scaffold(
        backgroundColor: backgroundColor ?? QKColors.cream,
        appBar: appBar,
        body: child,
        bottomNavigationBar: bottomNavigationBar,
        floatingActionButton: floatingActionButton,
      );
    }

    return Scaffold(
      backgroundColor: QKColors.creamDark, // Fondo exterior en monitores ultra anchos
      body: Center(
        child: Container(
          width: 1200, // Ancho máximo ultra-premium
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
    );
  }
}
