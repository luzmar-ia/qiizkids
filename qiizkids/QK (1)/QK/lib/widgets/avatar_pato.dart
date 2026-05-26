import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_state.dart';
import '../core/theme.dart';
import 'dart:math' as math;

class AvatarPato extends StatelessWidget {
  final double size;
  final bool customAvatar;
  final bool transparentBg;
  const AvatarPato({
    super.key,
    this.size = 80,
    this.customAvatar = false,
    this.transparentBg = false,
  });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final alumno = customAvatar ? null : state.currentAlumno;

    if (transparentBg) {
      return SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          size: Size(size, size),
          painter: _DuckPainter(
            fondo: null, // No pintamos fondo en el painter si es transparente
            ropa: alumno?.ropaActiva,
            isCustom: customAvatar,
            transparent: true,
          ),
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: customAvatar ? QKColors.mintDark : const Color(0xFF2C3E50),
          width: customAvatar ? 3 : 4,
        ),
        boxShadow: const [
          BoxShadow(color: Color(0xFF2C3E50), offset: Offset(4, 4)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: CustomPaint(
          size: Size(size, size),
          painter: _DuckPainter(
            fondo: alumno?.fondoActivo,
            ropa: alumno?.ropaActiva,
            isCustom: customAvatar,
            transparent: false,
          ),
        ),
      ),
    );
  }
}

class _DuckPainter extends CustomPainter {
  final String? fondo;
  final String? ropa;
  final bool isCustom;
  final bool transparent;
  _DuckPainter({this.fondo, this.ropa, this.isCustom = false, this.transparent = false});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    if (!transparent) {
      _paintBg(canvas, s);
    }
    if (ropa == '🦸') _paintCape(canvas, s); // cape behind duck
    _paintDuck(canvas, s);
    if (ropa != null && ropa != '🦸') _paintAccessory(canvas, s);
  }

  // ── BACKGROUND ──────────────────────────────────────────────────────────
  void _paintBg(Canvas canvas, double s) {
    final rect = Rect.fromLTWH(0, 0, s, s);

    if (isCustom) {
      canvas.drawRect(rect, Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF81D4FA), Color(0xFF4FC3F7)],
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
        ).createShader(rect));
      final sp = Paint()..color = const Color(0x66FFFFFF);
      canvas.drawCircle(Offset(s * .15, s * .15), s * .02, sp);
      canvas.drawCircle(Offset(s * .85, s * .22), s * .015, sp);
      canvas.drawCircle(Offset(s * .7, s * .1), s * .025, sp);
      return;
    }

    switch (fondo) {
      case '🌲':
        _bgForest(canvas, s, rect);
        break;
      case '🚀':
        _bgSpace(canvas, s, rect);
        break;
      case '🏙️':
        _bgCity(canvas, s, rect);
        break;
      case '🌊':
        _bgOcean(canvas, s, rect);
        break;
      default:
        canvas.drawRect(rect, Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFF5C7A99), Color(0xFF4C5E78)],
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
          ).createShader(rect));
    }
  }

  void _bgForest(Canvas canvas, double s, Rect rect) {
    canvas.drawRect(rect, Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF87CEEB), Color(0xFFA8E6CF)],
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
      ).createShader(rect));
    // ground
    canvas.drawRect(Rect.fromLTWH(0, s * .72, s, s * .28),
        Paint()..color = const Color(0xFF66BB6A));
    canvas.drawRect(Rect.fromLTWH(0, s * .78, s, s * .22),
        Paint()..color = const Color(0xFF4CAF50));
    // sun
    canvas.drawCircle(Offset(s * .85, s * .12), s * .06,
        Paint()..color = const Color(0xFFFFEB3B));
    // trees
    _tree(canvas, s * .06, s * .42, s * .12, s * .32);
    _tree(canvas, s * .88, s * .48, s * .10, s * .26);
    _tree(canvas, s * .18, s * .52, s * .08, s * .22);
    _tree(canvas, s * .78, s * .55, s * .07, s * .18);
    // grass
    final gp = Paint()..color = const Color(0xFF388E3C);
    for (var g in [[.25, .76], [.5, .74], [.7, .77], [.1, .79], [.9, .75]]) {
      canvas.drawOval(Rect.fromCenter(
        center: Offset(s * g[0], s * g[1]), width: s * .05, height: s * .025), gp);
    }
  }

  void _tree(Canvas canvas, double x, double y, double w, double h) {
    canvas.drawRect(Rect.fromCenter(
      center: Offset(x, y + h * .35), width: w * .2, height: h * .35),
      Paint()..color = const Color(0xFF795548));
    final p1 = Path()..moveTo(x, y - h * .3)
      ..lineTo(x - w * .5, y + h * .1)..lineTo(x + w * .5, y + h * .1)..close();
    canvas.drawPath(p1, Paint()..color = const Color(0xFF388E3C));
    final p2 = Path()..moveTo(x, y - h * .5)
      ..lineTo(x - w * .4, y - h * .05)..lineTo(x + w * .4, y - h * .05)..close();
    canvas.drawPath(p2, Paint()..color = const Color(0xFF43A047));
  }

  void _bgSpace(Canvas canvas, double s, Rect rect) {
    canvas.drawRect(rect, Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF0D1B2A), Color(0xFF1A237E)],
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
      ).createShader(rect));
    final sp = Paint()..color = Colors.white;
    for (var p in [[.1,.1],[.3,.05],[.7,.12],[.9,.08],[.15,.3],[.5,.15],
        [.85,.35],[.25,.55],[.65,.45],[.95,.55],[.05,.75],[.4,.7],
        [.75,.8],[.55,.88],[.2,.9]]) {
      canvas.drawCircle(Offset(s * p[0], s * p[1]), s * .008, sp);
    }
    canvas.drawCircle(Offset(s * .8, s * .2), s * .015, sp);
    canvas.drawCircle(Offset(s * .12, s * .45), s * .012, sp);
    // planet
    canvas.drawCircle(Offset(s * .85, s * .75), s * .055,
        Paint()..color = const Color(0xFFE57373));
    canvas.drawOval(
      Rect.fromCenter(center: Offset(s * .85, s * .75), width: s * .16, height: s * .035),
      Paint()..color = const Color(0xFFEF9A9A)..style = PaintingStyle.stroke..strokeWidth = s * .007);
    // moon
    canvas.drawCircle(Offset(s * .15, s * .15), s * .045,
        Paint()..color = const Color(0xFFE0E0E0));
  }

  void _bgCity(Canvas canvas, double s, Rect rect) {
    canvas.drawRect(rect, Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFF8A65), Color(0xFFFFAB91), Color(0xFF90A4AE)],
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
      ).createShader(rect));
    canvas.drawCircle(Offset(s * .5, s * .15), s * .07,
        Paint()..color = const Color(0xFFFFE082));
    final bd = Paint()..color = const Color(0xFF546E7A);
    final bl = Paint()..color = const Color(0xFF78909C);
    canvas.drawRect(Rect.fromLTWH(s * .0, s * .38, s * .11, s * .62), bd);
    canvas.drawRect(Rect.fromLTWH(s * .13, s * .28, s * .1, s * .72), bd);
    canvas.drawRect(Rect.fromLTWH(s * .55, s * .33, s * .11, s * .67), bd);
    canvas.drawRect(Rect.fromLTWH(s * .87, s * .42, s * .13, s * .58), bd);
    canvas.drawRect(Rect.fromLTWH(s * .25, s * .48, s * .14, s * .52), bl);
    canvas.drawRect(Rect.fromLTWH(s * .68, s * .52, s * .13, s * .48), bl);
    final wp = Paint()..color = const Color(0xFFFFE082);
    for (var bx in [.03,.07,.16,.2,.29,.35,.58,.63,.72,.76,.9,.94]) {
      for (double by = .5; by < .88; by += .07) {
        canvas.drawRect(Rect.fromCenter(
          center: Offset(s * bx, s * by), width: s * .018, height: s * .022), wp);
      }
    }
    canvas.drawRect(Rect.fromLTWH(0, s * .9, s, s * .1),
        Paint()..color = const Color(0xFF37474F));
  }

  void _bgOcean(Canvas canvas, double s, Rect rect) {
    canvas.drawRect(rect, Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF4DD0E1), Color(0xFF0097A7), Color(0xFF006064)],
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
      ).createShader(rect));
    // waves
    final wv = Paint()..color = const Color(0x3300ACC1)..style = PaintingStyle.stroke..strokeWidth = s * .015;
    for (var wy in [.25, .45, .65, .85]) {
      final wp = Path()..moveTo(0, s * wy);
      for (double wx = 0; wx < s; wx += s * .15) {
        wp.quadraticBezierTo(wx + s * .04, s * wy - s * .025, wx + s * .075, s * wy);
        wp.quadraticBezierTo(wx + s * .11, s * wy + s * .025, wx + s * .15, s * wy);
      }
      canvas.drawPath(wp, wv);
    }
    // bubbles
    final bp = Paint()..color = const Color(0x44FFFFFF)..style = PaintingStyle.stroke..strokeWidth = s * .006;
    canvas.drawCircle(Offset(s * .2, s * .5), s * .025, bp);
    canvas.drawCircle(Offset(s * .75, s * .35), s * .02, bp);
    canvas.drawCircle(Offset(s * .6, s * .72), s * .018, bp);
    canvas.drawCircle(Offset(s * .1, s * .82), s * .012, bp);
    // fish
    _fish(canvas, s * .82, s * .6, s * .03, false);
    _fish(canvas, s * .12, s * .72, s * .025, true);
  }

  void _fish(Canvas canvas, double x, double y, double r, bool right) {
    final d = right ? 1.0 : -1.0;
    final fp = Paint()..color = const Color(0xFFFFAB40);
    canvas.drawOval(Rect.fromCenter(center: Offset(x, y), width: r * 2, height: r), fp);
    final t = Path()..moveTo(x - d * r, y)
      ..lineTo(x - d * r * 1.5, y - r * .5)..lineTo(x - d * r * 1.5, y + r * .5)..close();
    canvas.drawPath(t, fp);
    canvas.drawCircle(Offset(x + d * r * .35, y - r * .12), r * .12, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(x + d * r * .4, y - r * .12), r * .06, Paint()..color = Colors.black);
  }

  // ── DUCK ────────────────────────────────────────────────────────────────
  void _paintDuck(Canvas canvas, double s) {
    final cx = s * .50;
    final hcy = s * .34; // head center Y
    final hr = s * .17;  // head radius
    final bcy = s * .64; // body center Y
    final brx = s * .22; // body radius X
    final bry = s * .20; // body radius Y

    // shadow
    canvas.drawOval(Rect.fromCenter(
      center: Offset(cx, s * .87), width: brx * 1.5, height: s * .04),
      Paint()..color = const Color(0x26000000));

    // feet
    final feet = Paint()..color = const Color(0xFFFF8F00);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx - s * .07, s * .84), width: s * .08, height: s * .035), feet);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx + s * .07, s * .84), width: s * .08, height: s * .035), feet);

    // body
    canvas.drawOval(Rect.fromCenter(
      center: Offset(cx, bcy), width: brx * 2, height: bry * 2),
      Paint()..color = const Color(0xFFFFD54F));
    // body highlight (belly)
    canvas.drawOval(Rect.fromCenter(
      center: Offset(cx, bcy + s * .01), width: brx * 1.2, height: bry * 1.1),
      Paint()..color = const Color(0xFFFFE082));

    // wing
    final wing = Path();
    wing.moveTo(cx + s * .06, bcy - bry * .35);
    wing.quadraticBezierTo(cx + brx * 1.05, bcy - s * .02, cx + s * .08, bcy + bry * .45);
    wing.quadraticBezierTo(cx + brx * .6, bcy + s * .02, cx + s * .06, bcy - bry * .35);
    canvas.drawPath(wing, Paint()..color = const Color(0xFFFFC107));

    // neck connection
    canvas.drawOval(Rect.fromCenter(
      center: Offset(cx, hcy + hr * .7), width: hr * 1.1, height: hr * .7),
      Paint()..color = const Color(0xFFFFD54F));

    // head
    canvas.drawCircle(Offset(cx, hcy), hr, Paint()..color = const Color(0xFFFFD54F));

    // cheek
    canvas.drawCircle(Offset(cx + hr * .35, hcy + hr * .25), s * .035,
        Paint()..color = const Color(0x33FF8A65));

    // eye white
    canvas.drawOval(Rect.fromCenter(
      center: Offset(cx + hr * .2, hcy - hr * .1), width: s * .07, height: s * .08),
      Paint()..color = Colors.white);
    // pupil
    canvas.drawCircle(Offset(cx + hr * .25, hcy - hr * .08), s * .025,
        Paint()..color = const Color(0xFF212121));
    // eye shine
    canvas.drawCircle(Offset(cx + hr * .28, hcy - hr * .14), s * .008,
        Paint()..color = Colors.white);

    // beak
    final beak = Path();
    beak.moveTo(cx + hr * .55, hcy + hr * .05);
    beak.lineTo(cx + hr * 1.15, hcy + hr * .2);
    beak.lineTo(cx + hr * .55, hcy + hr * .45);
    beak.close();
    canvas.drawPath(beak, Paint()..color = const Color(0xFFFF8F00));
    // beak line
    canvas.drawLine(
      Offset(cx + hr * .55, hcy + hr * .22),
      Offset(cx + hr * 1.1, hcy + hr * .2),
      Paint()..color = const Color(0xFFE65100)..strokeWidth = s * .006);
  }

  // ── ACCESSORIES ─────────────────────────────────────────────────────────
  void _paintAccessory(Canvas canvas, double s) {
    final cx = s * .50;
    final hcy = s * .34;
    final hr = s * .17;
    final bcy = s * .64;

    switch (ropa) {
      case '🧢': _drawCap(canvas, s, cx, hcy, hr); break;
      case '🕶️': _drawGlasses(canvas, s, cx, hcy, hr); break;
      case '👑': _drawCrown(canvas, s, cx, hcy, hr); break;
      case '🎀': _drawBow(canvas, s, cx, hcy, hr, bcy); break;
      case '🧣': _drawScarf(canvas, s, cx, hcy, hr, bcy); break;
    }
  }

  void _drawCap(Canvas canvas, double s, double cx, double hcy, double hr) {
    // brim
    canvas.drawOval(Rect.fromCenter(
      center: Offset(cx + hr * .15, hcy - hr * .55), width: hr * 1.8, height: hr * .35),
      Paint()..color = const Color(0xFFE53935));
    // cap dome
    final cap = Path();
    cap.moveTo(cx - hr * .65, hcy - hr * .55);
    cap.quadraticBezierTo(cx - hr * .3, hcy - hr * 1.3, cx + hr * .5, hcy - hr * .9);
    cap.quadraticBezierTo(cx + hr * .8, hcy - hr * .7, cx + hr * .8, hcy - hr * .55);
    cap.lineTo(cx - hr * .65, hcy - hr * .55);
    cap.close();
    canvas.drawPath(cap, Paint()..color = const Color(0xFFE53935));
    // button on top
    canvas.drawCircle(Offset(cx + hr * .1, hcy - hr * 1.05), s * .015,
        Paint()..color = const Color(0xFFC62828));
  }

  void _drawGlasses(Canvas canvas, double s, double cx, double hcy, double hr) {
    final gp = Paint()..color = const Color(0xFF212121)..style = PaintingStyle.stroke..strokeWidth = s * .012;
    // left lens
    canvas.drawOval(Rect.fromCenter(
      center: Offset(cx, hcy - hr * .05), width: hr * .6, height: hr * .5), gp);
    // right lens
    canvas.drawOval(Rect.fromCenter(
      center: Offset(cx + hr * .55, hcy - hr * .05), width: hr * .6, height: hr * .5), gp);
    // bridge
    canvas.drawLine(Offset(cx + hr * .18, hcy - hr * .05),
        Offset(cx + hr * .37, hcy - hr * .05), gp);
    // tint
    final tint = Paint()..color = const Color(0x44000000);
    canvas.drawOval(Rect.fromCenter(
      center: Offset(cx, hcy - hr * .05), width: hr * .55, height: hr * .45), tint);
    canvas.drawOval(Rect.fromCenter(
      center: Offset(cx + hr * .55, hcy - hr * .05), width: hr * .55, height: hr * .45), tint);
  }

  void _drawCrown(Canvas canvas, double s, double cx, double hcy, double hr) {
    final crownY = hcy - hr * .75;
    final crownH = hr * .55;
    final crownW = hr * 1.1;

    // base
    canvas.drawRect(Rect.fromCenter(
      center: Offset(cx, crownY + crownH * .35), width: crownW, height: crownH * .25),
      Paint()..color = const Color(0xFFFFD700));

    // points
    final crown = Path();
    crown.moveTo(cx - crownW * .5, crownY + crownH * .25);
    crown.lineTo(cx - crownW * .4, crownY - crownH * .3);
    crown.lineTo(cx - crownW * .2, crownY + crownH * .1);
    crown.lineTo(cx, crownY - crownH * .45);
    crown.lineTo(cx + crownW * .2, crownY + crownH * .1);
    crown.lineTo(cx + crownW * .4, crownY - crownH * .3);
    crown.lineTo(cx + crownW * .5, crownY + crownH * .25);
    crown.close();
    canvas.drawPath(crown, Paint()..color = const Color(0xFFFFD700));

    // gems
    canvas.drawCircle(Offset(cx, crownY - crownH * .15), s * .012,
        Paint()..color = const Color(0xFFE53935));
    canvas.drawCircle(Offset(cx - crownW * .28, crownY + crownH * .05), s * .008,
        Paint()..color = const Color(0xFF42A5F5));
    canvas.drawCircle(Offset(cx + crownW * .28, crownY + crownH * .05), s * .008,
        Paint()..color = const Color(0xFF42A5F5));
  }

  void _drawBow(Canvas canvas, double s, double cx, double hcy, double hr, double bcy) {
    final bowY = hcy + hr * .85;
    final bowPaint = Paint()..color = const Color(0xFFE91E63);
    // left loop
    canvas.drawOval(Rect.fromCenter(
      center: Offset(cx - s * .04, bowY), width: s * .06, height: s * .04), bowPaint);
    // right loop
    canvas.drawOval(Rect.fromCenter(
      center: Offset(cx + s * .04, bowY), width: s * .06, height: s * .04), bowPaint);
    // center knot
    canvas.drawCircle(Offset(cx, bowY), s * .015,
        Paint()..color = const Color(0xFFC2185B));
  }

  void _drawScarf(Canvas canvas, double s, double cx, double hcy, double hr, double bcy) {
    final scarfY = hcy + hr * .7;
    final scarfPaint = Paint()..color = const Color(0xFF4CAF50);

    // wrapped part (arc around neck)
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, scarfY), width: hr * 1.5, height: hr * .7),
      0, math.pi, true, scarfPaint);
    canvas.drawOval(Rect.fromCenter(
      center: Offset(cx, scarfY - hr * .05), width: hr * 1.5, height: hr * .35), scarfPaint);

    // hanging tail
    final tail = Path();
    tail.moveTo(cx + hr * .3, scarfY + hr * .1);
    tail.quadraticBezierTo(cx + hr * .5, scarfY + hr * .6, cx + hr * .25, scarfY + hr * .9);
    tail.lineTo(cx + hr * .1, scarfY + hr * .85);
    tail.quadraticBezierTo(cx + hr * .35, scarfY + hr * .5, cx + hr * .15, scarfY + hr * .1);
    tail.close();
    canvas.drawPath(tail, scarfPaint);

    // stripes
    final stripe = Paint()..color = const Color(0xFFC62828)..strokeWidth = s * .006..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(cx - hr * .55, scarfY), Offset(cx + hr * .55, scarfY), stripe);
    canvas.drawLine(Offset(cx - hr * .45, scarfY + hr * .12), Offset(cx + hr * .45, scarfY + hr * .12), stripe);
  }

  void _paintCape(Canvas canvas, double s) {
    final cx = s * .50;
    final bcy = s * .64;
    final brx = s * .22;

    // cape flows behind
    final cape = Path();
    cape.moveTo(cx - brx * .6, bcy - s * .18);
    cape.quadraticBezierTo(cx - brx * 1.4, bcy + s * .05, cx - brx * 1.2, s * .88);
    cape.lineTo(cx + brx * 1.2, s * .88);
    cape.quadraticBezierTo(cx + brx * 1.4, bcy + s * .05, cx + brx * .6, bcy - s * .18);
    cape.close();
    canvas.drawPath(cape, Paint()..color = const Color(0xFFD32F2F));

    // inner highlight
    final inner = Path();
    inner.moveTo(cx - brx * .4, bcy - s * .12);
    inner.quadraticBezierTo(cx - brx * 1.0, bcy + s * .08, cx - brx * .8, s * .85);
    inner.lineTo(cx + brx * .8, s * .85);
    inner.quadraticBezierTo(cx + brx * 1.0, bcy + s * .08, cx + brx * .4, bcy - s * .12);
    inner.close();
    canvas.drawPath(inner, Paint()..color = const Color(0xFFE57373));
  }

  @override
  bool shouldRepaint(covariant _DuckPainter old) =>
      old.fondo != fondo || old.ropa != ropa || old.isCustom != isCustom;
}
