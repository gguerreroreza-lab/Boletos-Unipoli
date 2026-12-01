import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../models/showtime.dart';
import '../services/cinema_service.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/error_retry.dart';
import 'checkout_screen.dart';

class SeatSelectionScreen extends StatefulWidget {
  final Movie movie;
  final Showtime showtime;

  const SeatSelectionScreen({
    super.key,
    required this.movie,
    required this.showtime,
  });

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  static const _rows = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J'];
  static const _cols = 20;
  static const _maxSeats = 8;
  static const _occupiedColor = Color(0xFFB8BDC9);

  final _service = CinemaService();
  Set<String> _occupied = {};
  final List<String> _selected = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final occupied = await _service.getOccupiedSeats(widget.showtime.id);
      if (!mounted) return;
      setState(() {
        _occupied = occupied;
        _selected.removeWhere(occupied.contains);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = CinemaService.errorMessage(e);
        _loading = false;
      });
    }
  }

  void _toggle(String id) {
    if (_selected.contains(id)) {
      setState(() => _selected.remove(id));
    } else if (_selected.length >= _maxSeats) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(
          content: Text('Máximo $_maxSeats asientos por compra'),
          behavior: SnackBarBehavior.floating,
        ));
    } else {
      setState(() {
        _selected.add(id);
        _selected.sort(seatCompare);
      });
    }
  }

  Future<void> _goToCheckout() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CheckoutScreen(
          movie: widget.movie,
          showtime: widget.showtime,
          seats: List<String>.from(_selected),
        ),
      ),
    );
    if (mounted) _load(); // por si alguien ocupó asientos mientras tanto
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.showtime;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.movie.title,
                style: const TextStyle(fontSize: 16),
                overflow: TextOverflow.ellipsis),
            Text(
              '${longDate(s.startsAt)} · ${hourText(s.startsAt)} · ${s.room} · ${s.format}',
              style: const TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? ErrorRetry(message: _error!, onRetry: _load)
              : Column(
                  children: [
                    const SizedBox(height: 16),
                    _screenIndicator(),
                    const SizedBox(height: 16),
                    Expanded(
                      child: InteractiveViewer(
                        minScale: 1,
                        maxScale: 3,
                        child: LayoutBuilder(
                          builder: (context, c) => _grid(c.maxWidth),
                        ),
                      ),
                    ),
                    _legend(),
                    _bottomBar(),
                  ],
                ),
    );
  }

  Widget _screenIndicator() => Column(
        children: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 40),
            height: 6,
            decoration: const BoxDecoration(
              color: AppTheme.primary,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
            ),
          ),
          const SizedBox(height: 4),
          const Text('PANTALLA',
              style: TextStyle(fontSize: 10, color: AppTheme.textGrey)),
        ],
      );

  Widget _grid(double maxWidth) {
    const labelW = 14.0;
    const gap = 12.0;
    final available = maxWidth - 24 - labelW - gap;
    final cell = available / _cols;
    final size = cell - 2.4;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final row in _rows)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: labelW,
                  child: Text(row,
                      style: const TextStyle(
                          fontSize: 9, color: AppTheme.textGrey)),
                ),
                for (var n = 1; n <= _cols; n++) ...[
                  if (n == 11) const SizedBox(width: gap),
                  _seat('$row$n', size),
                ],
              ],
            ),
        ],
      ),
    );
  }

  Widget _seat(String id, double size) {
    final occupied = _occupied.contains(id);
    final selected = _selected.contains(id);

    Color fill;
    Color border;
    if (occupied) {
      fill = _occupiedColor;
      border = _occupiedColor;
    } else if (selected) {
      fill = AppTheme.accent;
      border = AppTheme.accent;
    } else {
      fill = Colors.white;
      border = AppTheme.primary;
    }

    return GestureDetector(
      onTap: occupied ? null : () => _toggle(id),
      child: Container(
        width: size,
        height: size,
        margin: const EdgeInsets.all(1.2),
        decoration: BoxDecoration(
          color: fill,
          border: Border.all(color: border),
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(4),
            bottom: Radius.circular(1.5),
          ),
        ),
      ),
    );
  }

  Widget _legend() => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _legendItem(Colors.white, AppTheme.primary, 'Disponible'),
            const SizedBox(width: 16),
            _legendItem(AppTheme.accent, AppTheme.accent, 'Seleccionado'),
            const SizedBox(width: 16),
            _legendItem(_occupiedColor, _occupiedColor, 'Ocupado'),
          ],
        ),
      );

  Widget _legendItem(Color fill, Color border, String text) => Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: fill,
              border: Border.all(color: border),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(fontSize: 11)),
        ],
      );

  Widget _bottomBar() {
    final total = widget.showtime.price * _selected.length;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Color(0x1F000000), blurRadius: 8, offset: Offset(0, -2)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _selected.isEmpty
                        ? 'Selecciona tus asientos'
                        : _selected.join(', '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                  Text(
                    money(total),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              height: 46,
              child: ElevatedButton(
                onPressed: _selected.isEmpty ? null : _goToCheckout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Proceder al Pago',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
