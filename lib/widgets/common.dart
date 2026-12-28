import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../api/models.dart';
import '../state/app_state.dart';
import '../theme.dart';

/// Logo AcidTalk disegnato in codice (nessun asset esterno).
/// Logo AcidTalk "Goccia acida": fumetto a goccia lime con tre puntini su fondo melanzana
/// e pallino blu di notifica. Stessa geometria delle icone delle app (viewBox 1024).
class Logo extends StatelessWidget {
  final double size;
  const Logo({super.key, this.size = 32});

  @override
  Widget build(BuildContext context) => SizedBox(width: size, height: size, child: const CustomPaint(painter: _LogoPainter()));
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();
  static const aubergine = Color(0xFF3F0E40), lime = Color(0xFFC6F03A), blue = Color(0xFF1D9BD1);

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 1024;
    canvas.scale(k);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 1024, 1024), const Radius.circular(230)), Paint()..color = aubergine);
    const r = Radius.circular(280);
    final drop = Path()
      ..moveTo(232, 792)
      ..lineTo(232, 512)
      ..arcToPoint(const Offset(512, 232), radius: r)
      ..arcToPoint(const Offset(792, 512), radius: r)
      ..arcToPoint(const Offset(512, 792), radius: r)
      ..close();
    canvas.drawPath(drop, Paint()..color = lime..isAntiAlias = true);
    final dot = Paint()..color = aubergine;
    for (final x in const [382.0, 512.0, 642.0]) {
      canvas.drawCircle(Offset(x, 512), 46, dot);
    }
    canvas.drawCircle(const Offset(770, 262), 58, Paint()..color = blue);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class Avatar extends StatelessWidget {
  final AppUser user;
  final double size;
  final bool showPresence;
  const Avatar(this.user, {super.key, this.size = 36, this.showPresence = false});

  @override
  Widget build(BuildContext context) {
    final at = AT.of(context);
    final api = context.read<AppState?>()?.api;
    final url = user.avatarUrl != null && api != null ? api.abs(user.avatarUrl!) : null;
    final box = url != null
        ? ClipRRect(
            borderRadius: BorderRadius.circular(size * .22),
            child: Image.network(url, width: size, height: size, fit: BoxFit.cover, errorBuilder: (_, _, _) => _initialsBox()),
          )
        : _initialsBox();
    if (!showPresence) return box;
    return Stack(clipBehavior: Clip.none, children: [
      box,
      Positioned(
        right: -2,
        bottom: -2,
        child: Container(
          width: size * .36,
          height: size * .36,
          decoration: BoxDecoration(
            color: user.online ? at.online : at.sidebar,
            shape: BoxShape.circle,
            border: Border.all(color: user.online ? at.sidebar : at.sidebarMuted, width: 2),
          ),
        ),
      ),
    ]);
  }

  Widget _initialsBox() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: user.isAi ? null : hexColor(user.avatarColor),
        gradient: user.isAi ? const LinearGradient(colors: [Color(0xFF7C3AED), Color(0xFF1264A3)]) : null,
        borderRadius: BorderRadius.circular(size * .22),
      ),
      alignment: Alignment.center,
      child: user.isAi
          ? Icon(Icons.auto_awesome_outlined, color: Colors.white, size: size * .55)
          : user.isBot
              ? Icon(Icons.smart_toy_outlined, color: Colors.white, size: size * .55)
              : Text(user.initials, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: size * .38)),
    );
  }
}

String fmtTime(DateTime d) => DateFormat.Hm('it_IT').format(d);

String fmtDay(DateTime d) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(d.year, d.month, d.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) return 'Oggi';
  if (diff == 1) return 'Ieri';
  return DateFormat(d.year == now.year ? 'EEEE d MMMM' : 'd MMMM y', 'it_IT').format(d);
}

String fmtDuration(Duration d) {
  final s = d.inSeconds;
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

String fmtSize(int b) {
  if (b < 1024) return '$b B';
  if (b < 1024 * 1024) return '${(b / 1024).toStringAsFixed(0)} KB';
  return '${(b / 1024 / 1024).toStringAsFixed(1)} MB';
}

void toast(BuildContext context, String msg) {
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));
}
