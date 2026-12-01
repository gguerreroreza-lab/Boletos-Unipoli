import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/movie.dart';
import '../models/showtime.dart';
import '../services/cinema_service.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/poster.dart';
import 'ticket_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final Movie movie;
  final Showtime showtime;
  final List<String> seats;

  const CheckoutScreen({
    super.key,
    required this.movie,
    required this.showtime,
    required this.seats,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _numberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();
  final _service = CinemaService();
  bool _paying = false;

  double get _total => widget.showtime.price * widget.seats.length;

  @override
  void dispose() {
    _nameController.dispose();
    _numberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(text),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
      ));
  }

  String? _validateName(String? v) =>
      (v?.trim().isEmpty ?? true) ? 'Ingresa el nombre de la tarjeta' : null;

  // Pago simulado: acepta cualquier número de 16 dígitos.
  String? _validateNumber(String? v) {
    final n = v ?? '';
    if (n.length != 16) return 'Debe tener 16 dígitos';
    return null;
  }

  String? _validateExpiry(String? v) {
    final text = v ?? '';
    if (!RegExp(r'^(0[1-9]|1[0-2])/\d{2}$').hasMatch(text)) return 'MM/AA';
    final month = int.parse(text.substring(0, 2));
    final year = 2000 + int.parse(text.substring(3));
    if (!DateTime(year, month + 1).isAfter(DateTime.now())) {
      return 'Tarjeta vencida';
    }
    return null;
  }

  String? _validateCvv(String? v) {
    final n = v ?? '';
    return (n.length == 3 || n.length == 4) ? null : 'CVV no válido';
  }

  Future<void> _pay() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _paying = true);
    try {
      // Pago simulado: no se envía ni se guarda ningún dato de la tarjeta.
      await Future.delayed(const Duration(milliseconds: 1200));
      final id = await _service.buyTicket(widget.showtime.id, widget.seats);
      final ticket = await _service.getTicket(id);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => TicketScreen(ticket: ticket, justPurchased: true),
        ),
        (route) => route.isFirst,
      );
    } catch (e) {
      if (!mounted) return;
      _showMessage(CinemaService.errorMessage(e));
      // Si el asiento ya estaba ocupado, regresa a elegir otros
      if (e.toString().contains('23505')) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.showtime;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        title: const Text('Pago'),
      ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Poster(
                          movie: widget.movie,
                          width: 64,
                          height: 92,
                          radius: 8,
                          titleSize: 9),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.movie.title,
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.primary)),
                            const SizedBox(height: 4),
                            Text(
                                '${longDate(s.startsAt)} · ${hourText(s.startsAt)} hrs',
                                style: const TextStyle(fontSize: 12)),
                            Text('${s.cinemaName} · ${s.room} · ${s.format}',
                                style: const TextStyle(
                                    fontSize: 12, color: AppTheme.textGrey)),
                            const SizedBox(height: 4),
                            Text('Asientos: ${widget.seats.join(', ')}',
                                style: const TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${widget.seats.length} x ${money(s.price)}',
                          style: const TextStyle(color: AppTheme.textGrey)),
                      Text(money(_total),
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primary)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text('Datos de la tarjeta',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  CustomTextField(
                    hint: 'Nombre en la tarjeta',
                    icon: Icons.person_outline,
                    controller: _nameController,
                    validator: _validateName,
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    hint: 'Número de tarjeta (16 dígitos)',
                    icon: Icons.credit_card,
                    controller: _numberController,
                    keyboardType: TextInputType.number,
                    validator: _validateNumber,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(16),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: CustomTextField(
                          hint: 'MM/AA',
                          icon: Icons.calendar_today_outlined,
                          controller: _expiryController,
                          keyboardType: TextInputType.number,
                          validator: _validateExpiry,
                          inputFormatters: [_ExpiryFormatter()],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          hint: 'CVV',
                          icon: Icons.lock_outline,
                          obscure: true,
                          controller: _cvvController,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.done,
                          validator: _validateCvv,
                          onSubmitted: (_) => _pay(),
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(4),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Pago simulado para pruebas: no se realiza ningún cobro ni se guarda la tarjeta.',
              style: TextStyle(fontSize: 11, color: AppTheme.textGrey),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _paying ? null : _pay,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _paying
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : Text('Pagar ${money(_total)}',
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 4) digits = digits.substring(0, 4);
    final text = digits.length > 2
        ? '${digits.substring(0, 2)}/${digits.substring(2)}'
        : digits;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}