import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';

class MatchDrawLines extends StatefulWidget {
  final List<String> leftItems;
  final List<String> rightItems;
  final List<int> correctMapping; // index of rightItem for each leftItem
  final VoidCallback onAllMatched;
  final bool isAnswered;

  const MatchDrawLines({
    super.key,
    required this.leftItems,
    required this.rightItems,
    required this.correctMapping,
    required this.onAllMatched,
    this.isAnswered = false,
  });

  @override
  State<MatchDrawLines> createState() => _MatchDrawLinesState();
}

class _MatchDrawLinesState extends State<MatchDrawLines> {
  final List<_MatchLine> _lines = [];
  Offset? _currentDrag;
  int? _dragStartIndex;

  final GlobalKey _leftColKey = GlobalKey();
  final GlobalKey _rightColKey = GlobalKey();
  final List<GlobalKey> _leftKeys = [];
  final List<GlobalKey> _rightKeys = [];

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < widget.leftItems.length; i++) {
      _leftKeys.add(GlobalKey());
    }
    for (int i = 0; i < widget.rightItems.length; i++) {
      _rightKeys.add(GlobalKey());
    }
  }

  void _onPanStart(DragStartDetails details, int leftIndex) {
    if (widget.isAnswered || _lines.any((line) => line.leftIndex == leftIndex)) {
      return;
    }
    
    // Find the center of the left widget
    final RenderBox rb = _leftKeys[leftIndex].currentContext!.findRenderObject() as RenderBox;
    final Offset center = rb.localToGlobal(rb.size.center(Offset.zero));
    final RenderBox parentBox = context.findRenderObject() as RenderBox;
    final Offset localCenter = parentBox.globalToLocal(center);

    setState(() {
      _dragStartIndex = leftIndex;
      _currentDrag = localCenter;
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_dragStartIndex == null) {
      return;
    }
    setState(() {
      _currentDrag = details.localPosition;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (_dragStartIndex == null || _currentDrag == null) return;

    // Check if currentDrag is over any right item
    int? matchedRightIndex;
    final RenderBox parentBox = context.findRenderObject() as RenderBox;

    for (int i = 0; i < widget.rightItems.length; i++) {
      if (_lines.any((line) => line.rightIndex == i)) {
        continue;
      }

      final RenderBox? rb = _rightKeys[i].currentContext?.findRenderObject() as RenderBox?;
      if (rb != null) {
        final position = rb.localToGlobal(Offset.zero);
        final localPos = parentBox.globalToLocal(position);
        final rect = localPos & rb.size;
        if (rect.contains(_currentDrag!)) {
          matchedRightIndex = i;
          break;
        }
      }
    }

    if (matchedRightIndex != null && widget.correctMapping[_dragStartIndex!] == matchedRightIndex) {
      // Correct match!
      final RenderBox leftRb = _leftKeys[_dragStartIndex!].currentContext!.findRenderObject() as RenderBox;
      final Offset leftCenter = parentBox.globalToLocal(leftRb.localToGlobal(leftRb.size.centerRight(Offset.zero)));

      final RenderBox rightRb = _rightKeys[matchedRightIndex].currentContext!.findRenderObject() as RenderBox;
      final Offset rightCenter = parentBox.globalToLocal(rightRb.localToGlobal(rightRb.size.centerLeft(Offset.zero)));

      setState(() {
        _lines.add(_MatchLine(_dragStartIndex!, matchedRightIndex!, leftCenter, rightCenter));
      });

      if (_lines.length == widget.leftItems.length) {
        widget.onAllMatched();
      }
    } else if (matchedRightIndex != null) {
      // Wrong match
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('¡Ese no es el par correcto!', style: GoogleFonts.nunito()),
          backgroundColor: Colors.redAccent,
          duration: const Duration(milliseconds: 800),
        ),
      );
    }

    setState(() {
      _dragStartIndex = null;
      _currentDrag = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SingleChildScrollView(
        child: Stack(
          children: [
            // Content Columns
            Row(
              children: [
                Expanded(
                  key: _leftColKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(widget.leftItems.length, (i) {
                      final isMatched = _lines.any((line) => line.leftIndex == i);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GestureDetector(
                          onPanStart: (d) => _onPanStart(d, i),
                          onPanUpdate: _onPanUpdate,
                          onPanEnd: _onPanEnd,
                          child: Container(
                            key: _leftKeys[i],
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isMatched ? QKColors.mint.withValues(alpha: 0.2) : QKColors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: isMatched ? QKColors.mint : QKColors.creamDark, width: 2),
                            ),
                            child: Text(
                              widget.leftItems[i],
                              textAlign: TextAlign.center,
                              style: GoogleFonts.nunito(
                                color: QKColors.brown,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(width: 40),
                Expanded(
                  key: _rightColKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(widget.rightItems.length, (i) {
                      final isMatched = _lines.any((line) => line.rightIndex == i);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Container(
                          key: _rightKeys[i],
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isMatched ? QKColors.warning.withValues(alpha: 0.2) : QKColors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: isMatched ? QKColors.warning : QKColors.creamDark, width: 2),
                          ),
                          child: Text(
                            widget.rightItems[i],
                            textAlign: TextAlign.center,
                            style: GoogleFonts.nunito(
                              color: QKColors.brown,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
            
            // Custom Painter for Lines
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _LinesPainter(
                    lines: _lines,
                    currentDrag: _currentDrag,
                    startDragLeftIndex: _dragStartIndex,
                    leftKeys: _leftKeys,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MatchLine {
  final int leftIndex;
  final int rightIndex;
  final Offset start;
  final Offset end;
  _MatchLine(this.leftIndex, this.rightIndex, this.start, this.end);
}

class _LinesPainter extends CustomPainter {
  final List<_MatchLine> lines;
  final Offset? currentDrag;
  final int? startDragLeftIndex;
  final List<GlobalKey> leftKeys;

  _LinesPainter({
    required this.lines,
    required this.currentDrag,
    required this.startDragLeftIndex,
    required this.leftKeys,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = QKColors.mint
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    for (var line in lines) {
      canvas.drawLine(line.start, line.end, paint);
    }

    if (currentDrag != null && startDragLeftIndex != null) {
      final RenderBox? rb = leftKeys[startDragLeftIndex!].currentContext?.findRenderObject() as RenderBox?;
      if (rb != null) {
        // Need to get local offset relative to the CustomPaint
        // We know it's stacked exactly on top of the content
        final centerRightLocal = rb.size.centerRight(Offset.zero);
        // We cheat a bit by trusting currentDrag which is already in the Stack's coordinates
        final RenderBox stackBox = rb.parent!.parent!.parent!.parent!.parent!.parent as RenderBox; // Rough estimate of parent
        final startPos = stackBox.globalToLocal(rb.localToGlobal(centerRightLocal)); 

        paint.color = QKColors.brownLight.withValues(alpha: 0.5);
        canvas.drawLine(startPos, currentDrag!, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LinesPainter oldDelegate) {
    return true; // We animate drags
  }
}
