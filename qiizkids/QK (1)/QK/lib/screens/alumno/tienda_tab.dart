import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme.dart';
import '../../widgets/avatar_pato.dart';
import 'package:provider/provider.dart';
import '../../core/app_state.dart';

class TiendaTab extends StatefulWidget {
  const TiendaTab({super.key});

  @override
  State<TiendaTab> createState() => _TiendaTabState();
}

class _TiendaTabState extends State<TiendaTab>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  int _selectedOutfit = -1; // index of item in dressing room

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  // ── Items por categoría ───────────────────────────────────────────────────
  static const _ropa = [
    _ShopItem(name: 'Estilo Urbano 🧢', emoji: '🧢', price: 350, level: 1, unlocked: true),
    _ShopItem(name: 'Lentes Estrella', emoji: '🕶️', price: 200, level: 1, unlocked: true),
    _ShopItem(name: 'Bufanda Menta', emoji: '🧣', price: 150, level: 2, unlocked: false),
    _ShopItem(name: 'Capa de Héroe', emoji: '🦸', price: 800, level: 10, unlocked: false),
    _ShopItem(name: 'Corbatín Elegante', emoji: '🎀', price: 100, level: 1, unlocked: true),
    _ShopItem(name: 'Corona Real', emoji: '👑', price: 1200, level: 15, unlocked: false),
  ];

  static const _fondos = [
    _ShopItem(name: 'Bosque Mágico', emoji: '🌲', price: 200, level: 2, unlocked: true),
    _ShopItem(name: 'Espacio Sideral', emoji: '🚀', price: 400, level: 6, unlocked: false),
    _ShopItem(name: 'Ciudad Futurista', emoji: '🏙️', price: 600, level: 9, unlocked: false),
    _ShopItem(name: 'Océano Profundo', emoji: '🌊', price: 350, level: 5, unlocked: false),
  ];



  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 650;

        // Widget del Vestidor (Closet de Cuack)
        Widget buildDressingRoom({required double height}) {
          return Consumer<AppState>(
            builder: (context, state, child) {
              final fondo = state.currentAlumno?.fondoActivo ?? '🌲';
              return Container(
                height: height,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: QKShadow.card,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    children: [
                      // Fondo ilustrado
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _DressingRoomBackgroundPainter(fondo: fondo),
                        ),
                      ),
                      // Contenido sobre el fondo
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Etiqueta superior izquierda
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color: QKColors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: QKShadow.card,
                              ),
                              child: Text(
                                "Closet de Cuack",
                                style: GoogleFonts.nunito(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  color: QKColors.brown,
                                ),
                              ),
                            ),
                            const Spacer(),
                            // Pato y bocadillo de diálogo alineados
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // Pato grande flotante y sin fondo/bordes
                                AvatarPato(size: isWide ? 100 : 110, transparentBg: true),
                                const SizedBox(width: 4),
                                // Bocadillo de diálogo
                                CustomPaint(
                                  painter: _BubbleSpeechPainter(),
                                  child: Container(
                                    margin: const EdgeInsets.only(left: 12),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                    child: Text(
                                      _selectedOutfit >= 0
                                          ? '¡Me veo increíble! 😎'
                                          : '¡Quiero verme\ncomo un héroe\nhoy!',
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.nunito(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: QKColors.brown,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            // Botones inferiores
                            Row(
                              children: [
                                Expanded(
                                  child: _TiendaButton(
                                    label: isWide ? 'Reiniciar' : 'Reiniciar Look',
                                    color: QKColors.creamDark,
                                    textColor: QKColors.brownLight,
                                    onTap: () {
                                      context.read<AppState>().resetLook();
                                      setState(() => _selectedOutfit = -1);
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _TiendaButton(
                                    label: isWide ? 'Guardar' : 'Guardar Atuendo',
                                    color: QKColors.mintDark,
                                    textColor: QKColors.white,
                                    onTap: () {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('¡Outfit guardado! 🎉',
                                              style: GoogleFonts.nunito()),
                                          backgroundColor: QKColors.mint,
                                          behavior: SnackBarBehavior.floating,
                                          shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12)),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }

        // Widget de los Tabs y la Rejilla de Ropa/Fondos
        Widget buildTabsAndGrid() {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Accesorios Geniales',
                      style: GoogleFonts.nunito(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: QKColors.brown,
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: QKColors.creamDark,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: TabBar(
                        controller: _tabCtrl,
                        onTap: (_) => setState(() {}),
                        isScrollable: true,
                        tabAlignment: TabAlignment.center,
                        indicator: BoxDecoration(
                          color: QKColors.mint,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        indicatorSize: TabBarIndicatorSize.tab,
                        labelColor: QKColors.white,
                        unselectedLabelColor: QKColors.brownLight,
                        labelStyle: GoogleFonts.nunito(
                            fontWeight: FontWeight.w700, fontSize: 12),
                        unselectedLabelStyle:
                            GoogleFonts.nunito(fontSize: 12),
                        dividerColor: Colors.transparent,
                        padding: const EdgeInsets.all(4),
                        tabs: const [
                          Tab(text: 'Ropa'),
                          Tab(text: 'Fondos'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabCtrl,
                  children: [
                    _ItemsGrid(
                      items: _ropa,
                      selectedIndex: _selectedOutfit,
                      onSelect: (i) => setState(() => _selectedOutfit = i),
                      isRopa: true,
                    ),
                    _ItemsGrid(
                      items: _fondos,
                      selectedIndex: _selectedOutfit,
                      onSelect: (i) => setState(() => _selectedOutfit = i),
                      isRopa: false,
                    ),
                  ],
                ),
              ),
            ],
          );
        }

        if (isWide) {
          // Vista Web / Escritorio (Dos columnas)
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 320,
                padding: const EdgeInsets.all(16),
                child: buildDressingRoom(height: double.infinity),
              ),
              Expanded(
                child: buildTabsAndGrid(),
              ),
            ],
          );
        } else {
          // Vista Móvil (Vertical)
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: buildDressingRoom(height: 230),
              ),
              Expanded(
                child: buildTabsAndGrid(),
              ),
            ],
          );
        }
      },
    );
  }
}

class _ItemsGrid extends StatelessWidget {
  final List<_ShopItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final bool isRopa;

  const _ItemsGrid({
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
    required this.isRopa,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        int cols = 2;
        if (constraints.maxWidth > 550) {
          cols = 4;
        } else if (constraints.maxWidth > 350) {
          cols = 3;
        }
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.85,
          ),
          itemCount: items.length,
          itemBuilder: (_, i) {
            final item = items[i];
            final isSelected = selectedIndex == i;
            return _ShopCard(
              item: item,
              isSelected: isSelected,
              isRopa: isRopa,
              onTap: () => onSelect(i),
            );
          },
        );
      },
    );
  }
}

class _ShopCard extends StatelessWidget {
  final _ShopItem item;
  final bool isSelected;
  final bool isRopa;
  final VoidCallback onTap;

  const _ShopCard({
    required this.item,
    required this.isSelected,
    required this.isRopa,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: isSelected
            ? QKColors.mint.withValues(alpha: 0.08)
            : QKColors.white,
        borderRadius: BorderRadius.circular(QKRadius.card),
        border: Border.all(
          color: isSelected ? QKColors.mint : Colors.transparent,
          width: 2,
        ),
        boxShadow: QKShadow.card,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(QKRadius.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(QKRadius.card),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Center(
                    child: Text(
                      item.emoji,
                      style: const TextStyle(fontSize: 52),
                    ),
                  ),
                ),
                Text(
                  item.name,
                  style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: QKColors.brown,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      item.unlocked
                          ? 'Desbloqueado'
                          : 'Nv. ${item.level} Req.',
                      style: GoogleFonts.nunito(
                        fontSize: 11,
                        color: item.unlocked
                            ? QKColors.success
                            : QKColors.brownLight,
                      ),
                    ),
                    _BuyButton(item: item, isRopa: isRopa, onTapParent: onTap),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BuyButton extends StatelessWidget {
  final _ShopItem item;
  final bool isRopa;
  final VoidCallback onTapParent;
  const _BuyButton({required this.item, required this.isRopa, required this.onTapParent});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isBought = state.currentAlumno?.itemsComprados.contains(item.name) ?? false;
    final isUnlocked = item.unlocked || isBought;
    
    final isEquipped = (isRopa && state.currentAlumno?.ropaActiva == item.emoji) ||
                       (!isRopa && state.currentAlumno?.fondoActivo == item.emoji);

    final color = isEquipped ? QKColors.success : (isUnlocked ? QKColors.mint : QKColors.brownLight);
    return GestureDetector(
      onTap: () {
        onTapParent();
        if (isEquipped) return;
        if (isUnlocked) {
          state.equipItem(item.emoji, isRopa);
        } else {
          state.buyItem(item.emoji, item.price, isRopa, item.name);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isEquipped ? 'Puesto' : (isUnlocked ? 'Equipar' : 'Comprar'),
            style: GoogleFonts.nunito(
              color: QKColors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (!isUnlocked) ...[
            const SizedBox(width: 4),
            Text(
              '${item.price}',
              style: GoogleFonts.nunito(
                color: QKColors.white,
                fontSize: 10,
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
}

class _TiendaButton extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  const _TiendaButton({
    required this.label,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.nunito(
              color: textColor,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}

class _ShopItem {
  final String name;
  final String emoji;
  final int price;
  final int level;
  final bool unlocked;
  const _ShopItem({
    required this.name,
    required this.emoji,
    required this.price,
    required this.level,
    required this.unlocked,
  });
}

class _BubbleSpeechPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
          Rect.fromLTWH(12, 0, size.width - 12, size.height),
          const Radius.circular(18)))
      ..moveTo(12, size.height * 0.5 - 8)
      ..lineTo(0, size.height * 0.5)
      ..lineTo(12, size.height * 0.5 + 8)
      ..close();

    canvas.drawShadow(path, Colors.black.withValues(alpha: 0.1), 4, true);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DressingRoomBackgroundPainter extends CustomPainter {
  final String fondo;
  _DressingRoomBackgroundPainter({required this.fondo});

  @override
  void paint(Canvas canvas, Size size) {
    switch (fondo) {
      case '🌲':
        _paintForest(canvas, size);
        break;
      case '🚀':
        _paintSpace(canvas, size);
        break;
      case '🏙️':
        _paintCity(canvas, size);
        break;
      case '🌊':
        _paintOcean(canvas, size);
        break;
      default:
        _paintDefault(canvas, size);
    }
  }

  void _paintForest(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Cielo degradado (celeste suave a verde menta muy claro)
    final skyRect = Rect.fromLTWH(0, 0, w, h);
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFE0F7FA), Color(0xFFE8F5E9)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(skyRect);
    canvas.drawRect(skyRect, skyPaint);

    // Nubes
    final cloudPaint = Paint()..color = Colors.white.withValues(alpha: 0.6);
    _drawCloud(canvas, w * 0.25, h * 0.25, 20, cloudPaint);
    _drawCloud(canvas, w * 0.70, h * 0.20, 24, cloudPaint);

    // Colina trasera (verde medio suave)
    final hillBackPath = Path()
      ..moveTo(0, h * 0.85)
      ..quadraticBezierTo(w * 0.35, h * 0.60, w * 0.75, h * 0.75)
      ..quadraticBezierTo(w * 0.9, h * 0.8, w, h * 0.72)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
        hillBackPath, Paint()..color = const Color(0xFF81C784).withValues(alpha: 0.7));

    // Pinos de fondo en la colina trasera
    _drawSimplePineSilhouettes(canvas, w * 0.15, h * 0.68, 14, 30);
    _drawSimplePineSilhouettes(canvas, w * 0.30, h * 0.66, 11, 24);
    _drawSimplePineSilhouettes(canvas, w * 0.50, h * 0.67, 13, 28);
    _drawSimplePineSilhouettes(canvas, w * 0.65, h * 0.72, 10, 22);
    _drawSimplePineSilhouettes(canvas, w * 0.80, h * 0.76, 12, 26);

    // Colina frontal (donde se para el pato)
    final hillFrontPath = Path()
      ..moveTo(0, h * 0.92)
      ..quadraticBezierTo(w * 0.45, h * 0.74, w * 0.80, h * 0.82)
      ..quadraticBezierTo(w * 0.92, h * 0.84, w, h * 0.78)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(hillFrontPath, Paint()..color = const Color(0xFFA5D6A7));

    // Pinos de primer plano (izquierda)
    _drawDetailedPine(canvas, w * 0.06, h * 0.75, 25, 60);
    _drawDetailedPine(canvas, w * 0.14, h * 0.80, 18, 45);
    _drawDetailedPine(canvas, w * 0.03, h * 0.85, 20, 50);

    // Pinos de primer plano (derecha)
    _drawDetailedPine(canvas, w * 0.93, h * 0.74, 26, 62);
    _drawDetailedPine(canvas, w * 0.86, h * 0.80, 19, 48);
    _drawDetailedPine(canvas, w * 0.97, h * 0.84, 22, 52);
  }

  void _paintSpace(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Fondo degradado cósmico
    final bgRect = Rect.fromLTWH(0, 0, w, h);
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(bgRect);
    canvas.drawRect(bgRect, bgPaint);

    // Estrellas
    final starPaint = Paint()..color = Colors.white.withValues(alpha: 0.8);
    final randomStars = [
      Offset(w * 0.1, h * 0.15),
      Offset(w * 0.2, h * 0.35),
      Offset(w * 0.4, h * 0.10),
      Offset(w * 0.6, h * 0.25),
      Offset(w * 0.8, h * 0.15),
      Offset(w * 0.9, h * 0.40),
      Offset(w * 0.15, h * 0.60),
      Offset(w * 0.85, h * 0.55),
    ];
    for (var pos in randomStars) {
      canvas.drawCircle(pos, 1.5, starPaint);
    }
    // Estrellas grandes que brillan
    _drawGlintStar(canvas, w * 0.3, h * 0.25, 8);
    _drawGlintStar(canvas, w * 0.75, h * 0.12, 10);

    // Planeta con anillo
    _drawPlanetWithRing(canvas, w * 0.85, h * 0.35, 20);

    // Superficie lunar abajo
    final moonPath = Path()
      ..moveTo(0, h * 0.85)
      ..quadraticBezierTo(w * 0.3, h * 0.75, w * 0.6, h * 0.82)
      ..quadraticBezierTo(w * 0.8, h * 0.85, w, h * 0.78)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(moonPath, Paint()..color = const Color(0xFF90A4AE));

    // Cráteres lunares
    final craterPaint = Paint()..color = const Color(0xFF78909C);
    canvas.drawCircle(Offset(w * 0.15, h * 0.88), 12, craterPaint);
    canvas.drawCircle(Offset(w * 0.22, h * 0.92), 6, craterPaint);
    canvas.drawCircle(Offset(w * 0.50, h * 0.90), 8, craterPaint);
    canvas.drawCircle(Offset(w * 0.75, h * 0.88), 10, craterPaint);
  }

  void _paintCity(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Degradado atardecer
    final bgRect = Rect.fromLTWH(0, 0, w, h);
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFE100FF), Color(0xFF7F00FF)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(bgRect);
    canvas.drawRect(bgRect, bgPaint);

    // Sol atardecer
    final sunPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFFEB3B), Color(0x00FF8F00)],
      ).createShader(Rect.fromCircle(center: Offset(w * 0.5, h * 0.5), radius: 60));
    canvas.drawCircle(Offset(w * 0.5, h * 0.5), 60, sunPaint);

    // Siluetas de edificios (capa lejana)
    final buildPaintFar = Paint()..color = const Color(0xFF4A148C).withValues(alpha: 0.6);
    canvas.drawRect(Rect.fromLTWH(w * 0.08, h * 0.40, w * 0.12, h * 0.6), buildPaintFar);
    canvas.drawRect(Rect.fromLTWH(w * 0.25, h * 0.35, w * 0.15, h * 0.65), buildPaintFar);
    canvas.drawRect(Rect.fromLTWH(w * 0.55, h * 0.45, w * 0.12, h * 0.55), buildPaintFar);
    canvas.drawRect(Rect.fromLTWH(w * 0.75, h * 0.38, w * 0.14, h * 0.62), buildPaintFar);

    // Siluetas de edificios (capa cercana)
    final buildPaintClose = Paint()..color = const Color(0xFF311B92);
    canvas.drawRect(Rect.fromLTWH(0, h * 0.50, w * 0.10, h * 0.5), buildPaintClose);
    canvas.drawRect(Rect.fromLTWH(w * 0.15, h * 0.48, w * 0.14, h * 0.52), buildPaintClose);
    canvas.drawRect(Rect.fromLTWH(w * 0.40, h * 0.55, w * 0.18, h * 0.45), buildPaintClose);
    canvas.drawRect(Rect.fromLTWH(w * 0.65, h * 0.50, w * 0.12, h * 0.5), buildPaintClose);
    canvas.drawRect(Rect.fromLTWH(w * 0.84, h * 0.46, w * 0.16, h * 0.54), buildPaintClose);

    // Ventanitas con luces encendidas
    final windowPaint = Paint()..color = const Color(0xFFFFEB3B).withValues(alpha: 0.9);
    final winWidth = w * 0.015;
    final winHeight = h * 0.02;

    for (var xOffset in [w * 0.18, w * 0.23, w * 0.44, w * 0.51, w * 0.88, w * 0.93]) {
      for (double y = h * 0.60; y < h * 0.90; y += h * 0.08) {
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromLTWH(xOffset, y, winWidth, winHeight),
                const Radius.circular(2)),
            windowPaint);
      }
    }

    // Suelo de la calle
    canvas.drawRect(Rect.fromLTWH(0, h * 0.90, w, h * 0.10),
        Paint()..color = const Color(0xFF1A0C2E));
  }

  void _paintOcean(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Degradado submarino
    final bgRect = Rect.fromLTWH(0, 0, w, h);
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF00E5FF), Color(0xFF006064)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(bgRect);
    canvas.drawRect(bgRect, bgPaint);

    // Rayos de luz que entran desde arriba
    final lightPath = Path()
      ..moveTo(w * 0.2, 0)
      ..lineTo(w * 0.4, h)
      ..lineTo(w * 0.6, h)
      ..lineTo(w * 0.4, 0)
      ..close();
    canvas.drawPath(
        lightPath,
        Paint()
          ..shader = LinearGradient(
            colors: [Colors.white.withValues(alpha: 0.25), Colors.transparent],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ).createShader(Rect.fromLTWH(w * 0.2, 0, w * 0.4, h)));

    // Burbujas
    final bubblePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(Offset(w * 0.15, h * 0.40), 10, bubblePaint);
    canvas.drawCircle(Offset(w * 0.20, h * 0.25), 6, bubblePaint);
    canvas.drawCircle(Offset(w * 0.78, h * 0.35), 8, bubblePaint);
    canvas.drawCircle(Offset(w * 0.82, h * 0.50), 12, bubblePaint);

    // Algas en primer plano (izquierda y derecha)
    _drawKelp(canvas, w * 0.08, h * 0.95, 20, 90, const Color(0xFF004D40));
    _drawKelp(canvas, w * 0.92, h * 0.95, 18, 80, const Color(0xFF00796B));

    // Suelo marino de arena
    final sandPath = Path()
      ..moveTo(0, h * 0.90)
      ..quadraticBezierTo(w * 0.3, h * 0.84, w * 0.6, h * 0.92)
      ..quadraticBezierTo(w * 0.8, h * 0.94, w, h * 0.88)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(sandPath, Paint()..color = const Color(0xFFFFD54F));
  }

  void _paintDefault(Canvas canvas, Size size) {
    // Degradado alegre por defecto
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFFFFD54F), Color(0xFFFF8F00)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(rect));
  }

  // Métodos auxiliares de dibujo
  void _drawCloud(Canvas canvas, double x, double y, double size, Paint paint) {
    canvas.drawCircle(Offset(x, y), size, paint);
    canvas.drawCircle(Offset(x - size * 0.6, y + size * 0.2), size * 0.7, paint);
    canvas.drawCircle(Offset(x + size * 0.6, y + size * 0.2), size * 0.7, paint);
    canvas.drawRect(
        Rect.fromLTRB(x - size * 0.6, y, x + size * 0.6, y + size * 0.9), paint);
  }

  void _drawSimplePineSilhouettes(
      Canvas canvas, double x, double y, double w, double h) {
    final pinePaint = Paint()
      ..color = const Color(0xFF388E3C).withValues(alpha: 0.4);
    final path = Path()
      ..moveTo(x, y - h)
      ..lineTo(x - w * 0.5, y - h * 0.4)
      ..lineTo(x - w * 0.25, y - h * 0.4)
      ..lineTo(x - w * 0.7, y)
      ..lineTo(x + w * 0.7, y)
      ..lineTo(x + w * 0.25, y - h * 0.4)
      ..lineTo(x + w * 0.5, y - h * 0.4)
      ..close();
    canvas.drawPath(path, pinePaint);
  }

  void _drawDetailedPine(
      Canvas canvas, double x, double y, double w, double h) {
    // Tronco
    final trunkWidth = w * 0.22;
    final trunkHeight = h * 0.25;
    final trunkRect = Rect.fromLTWH(
        x - trunkWidth / 2, y - trunkHeight, trunkWidth, trunkHeight);
    canvas.drawRect(trunkRect, Paint()..color = const Color(0xFF5D4037));

    // Copas (tres niveles de triángulos)
    final leafPaint1 = Paint()..color = const Color(0xFF1B5E20);
    final leafPaint2 = Paint()..color = const Color(0xFF2E7D32);
    final leafPaint3 = Paint()..color = const Color(0xFF388E3C);

    // Nivel inferior
    final p1 = Path()
      ..moveTo(x, y - h * 0.8)
      ..lineTo(x - w * 0.5, y - h * 0.2)
      ..lineTo(x + w * 0.5, y - h * 0.2)
      ..close();
    canvas.drawPath(p1, leafPaint1);

    // Nivel medio
    final p2 = Path()
      ..moveTo(x, y - h * 1.1)
      ..lineTo(x - w * 0.4, y - h * 0.4)
      ..lineTo(x + w * 0.4, y - h * 0.4)
      ..close();
    canvas.drawPath(p2, leafPaint2);

    // Nivel superior
    final p3 = Path()
      ..moveTo(x, y - h * 1.35)
      ..lineTo(x - w * 0.3, y - h * 0.6)
      ..lineTo(x + w * 0.3, y - h * 0.6)
      ..close();
    canvas.drawPath(p3, leafPaint3);
  }

  void _drawGlintStar(Canvas canvas, double x, double y, double size) {
    final paint = Paint()..color = Colors.white;
    final path = Path()
      ..moveTo(x, y - size)
      ..quadraticBezierTo(x, y, x + size, y)
      ..quadraticBezierTo(x, y, x, y + size)
      ..quadraticBezierTo(x, y, x - size, y)
      ..quadraticBezierTo(x, y, x, y - size)
      ..close();
    canvas.drawPath(path, paint);
  }

  void _drawPlanetWithRing(Canvas canvas, double x, double y, double r) {
    final pPaint = Paint()..color = const Color(0xFFFFCC80);
    final rPaint = Paint()
      ..color = const Color(0xFFFFB74D).withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    canvas.drawCircle(Offset(x, y), r, pPaint);
    canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: r * 2.8, height: r * 0.6),
        rPaint);
  }

  void _drawKelp(
      Canvas canvas, double x, double y, double w, double h, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(x - w * 0.2, y);
    // Curva ondulada hacia arriba
    path.cubicTo(x - w * 0.8, y - h * 0.3, x + w * 0.8, y - h * 0.6, x, y - h);
    path.cubicTo(
        x + w * 0.6, y - h * 0.7, x - w * 0.4, y - h * 0.2, x + w * 0.2, y);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _DressingRoomBackgroundPainter oldDelegate) =>
      oldDelegate.fondo != fondo;
}

