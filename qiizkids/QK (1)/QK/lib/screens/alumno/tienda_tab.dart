import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme.dart';
import '../../widgets/clay_card.dart';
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
    return Column(
      children: [
        // ── Dressing Room ─────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Consumer<AppState>(
            builder: (context, state, child) {
              Color cardBg = const Color(0xFFE8F5E9);
              final fondo = state.currentAlumno?.fondoActivo;
              if (fondo == '🌲') {
                cardBg = Colors.green.shade200;
              } else if (fondo == '🚀') {
                cardBg = Colors.indigo.shade300;
              } else if (fondo == '🏙️') {
                cardBg = Colors.blueGrey.shade200;
              } else if (fondo == '🌊') {
                cardBg = Colors.cyan.shade200;
              }
              
              return ClayCard(
                color: cardBg,
                padding: const EdgeInsets.all(16),
                child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: QKColors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: QKShadow.card,
                      ),
                      child: Text(
                        "Closet de Cuack",
                        style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          color: QKColors.brown,
                        ),
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const AvatarPato(size: 80),
                    const SizedBox(width: 16),
                    ClayCard(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      child: Text(
                        _selectedOutfit >= 0
                            ? '¡Me veo increíble! 😎'
                            : '¡Quiero verme\ncomo un héroe\nhoy!',
                        style: GoogleFonts.nunito(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: QKColors.brown,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _TiendaButton(
                        label: 'Reiniciar Look',
                        color: QKColors.creamDark,
                        textColor: QKColors.brownLight,
                        onTap: () {
                          context.read<AppState>().resetLook();
                          setState(() => _selectedOutfit = -1);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _TiendaButton(
                        label: 'Guardar Atuendo',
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
          );
            },
          ),
        ),

        // ── Tab Bar ───────────────────────────────────────────────────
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

        // ── Items Grid ────────────────────────────────────────────────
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
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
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
