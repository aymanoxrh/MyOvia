import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/myovia_colors.dart';
import '../../core/router/routes.dart';

class BoutonPrincipal extends StatelessWidget {
  final String texte;
  final VoidCallback? onPressed;
  final bool avecFleche;
  final bool chargement;

  const BoutonPrincipal(
    this.texte, {
    super.key,
    this.onPressed,
    this.avecFleche = true,
    this.chargement = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MyoviaSpace.bouton,
      child: FilledButton(
        onPressed: chargement ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: MyoviaColors.chair,
          disabledBackgroundColor: MyoviaColors.chair.withValues(alpha: 0.55),
        ),
        child: chargement
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2.4, color: MyoviaColors.blanc),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(texte),
                  if (avecFleche) ...[
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward_rounded, size: 18),
                  ],
                ],
              ),
      ),
    );
  }
}

class BoutonSecondaire extends StatelessWidget {
  final String texte;
  final VoidCallback? onPressed;
  final IconData? icone;

  const BoutonSecondaire(this.texte, {super.key, this.onPressed, this.icone});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MyoviaSpace.bouton,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: MyoviaColors.chairProfonde,
          side: const BorderSide(color: MyoviaColors.chairProfonde, width: 1.5),
          shape: const StadiumBorder(),
          backgroundColor: MyoviaColors.blanc,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icone != null) ...[
              Icon(icone, size: 18),
              const SizedBox(width: 8),
            ],
            Text(
              texte,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

class BoutonRetour extends StatelessWidget {
  final VoidCallback? onTap;
  const BoutonRetour({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: MyoviaColors.blanc,
      shape: const CircleBorder(
          side: BorderSide(color: MyoviaColors.os, width: 1)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          if (onTap != null) {
            onTap!();
          } else if (context.canPop()) {
            context.pop();
          } else {
            context.go(RouteNames.accueil);
          }
        },
        customBorder: const CircleBorder(),
        child: const SizedBox(
          width: MyoviaSpace.retour,
          height: MyoviaSpace.retour,
          child: Icon(Icons.chevron_left_rounded,
              color: MyoviaColors.chair, size: 26),
        ),
      ),
    );
  }
}

class Carte extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? couleur;

  const Carte(
      {super.key, required this.child, this.padding, this.onTap, this.couleur});

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: couleur ?? MyoviaColors.blanc,
        borderRadius: BorderRadius.circular(MyoviaSpace.carte),
        border: Border.all(color: MyoviaColors.os, width: 1),
        boxShadow: [
          BoxShadow(
            color: MyoviaColors.midnight.withValues(alpha: 0.035),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
    if (onTap == null) return card;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(MyoviaSpace.carte),
      child: card,
    );
  }
}

class ChipMyovia extends StatelessWidget {
  final String label;
  final bool actif;
  final VoidCallback? onTap;

  const ChipMyovia(this.label, {super.key, this.actif = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: actif ? MyoviaColors.chair : MyoviaColors.blanc,
      shape: StadiumBorder(
        side: BorderSide(
          color: actif ? MyoviaColors.chair : MyoviaColors.os,
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: actif ? FontWeight.w600 : FontWeight.w400,
              color: actif ? MyoviaColors.blanc : MyoviaColors.midnight,
            ),
          ),
        ),
      ),
    );
  }
}

class ProgressionJours extends StatelessWidget {
  final int dureeJours;
  final int joursFaits;
  final double hauteur;

  const ProgressionJours({
    super.key,
    required this.dureeJours,
    required this.joursFaits,
    this.hauteur = 8,
  });

  @override
  Widget build(BuildContext context) {
    final fait = joursFaits.clamp(0, dureeJours);
    if (dureeJours <= 20) {
      return Row(
        children: List.generate(dureeJours, (i) {
          final done = i < fait;
          return Expanded(
            child: Container(
              height: hauteur,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: done ? MyoviaColors.chair : MyoviaColors.os,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          );
        }),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(
        value: dureeJours == 0 ? 0 : fait / dureeJours,
        minHeight: hauteur,
        backgroundColor: MyoviaColors.os,
        valueColor: const AlwaysStoppedAnimation<Color>(MyoviaColors.chair),
      ),
    );
  }
}

class TitreCarte extends StatelessWidget {
  final String texte;

  const TitreCarte(this.texte, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(texte, style: MyoviaText.titreCarte(context));
  }
}

class Vide extends StatelessWidget {
  final IconData icone;
  final String titre;
  final String texte;

  const Vide({
    super.key,
    required this.icone,
    required this.titre,
    required this.texte,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 44, color: MyoviaColors.os),
            const SizedBox(height: 12),
            TitreCarte(titre),
            const SizedBox(height: 6),
            Text(
              texte,
              textAlign: TextAlign.center,
              style: MyoviaText.legende(context),
            ),
          ],
        ),
      ),
    );
  }
}

class ChampSaisie extends StatelessWidget {
  final String label;
  final TextEditingController? controller;
  final String? hint;
  final IconData? prefixIcon;
  final Widget? suffix;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final bool readOnly;
  final VoidCallback? onTap;

  const ChampSaisie({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.prefixIcon,
    this.suffix,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.onChanged,
    this.readOnly = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: MyoviaColors.midnight,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: MyoviaColors.blanc,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: MyoviaColors.os, width: 1),
            boxShadow: [
              BoxShadow(
                color: MyoviaColors.midnight.withValues(alpha: 0.025),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextFormField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            readOnly: readOnly,
            onTap: onTap,
            onChanged: onChanged,
            validator: validator,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: MyoviaColors.midnight,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                fontSize: 14,
                color: MyoviaColors.texteSecondaire.withValues(alpha: 0.6),
              ),
              prefixIcon: prefixIcon != null
                  ? Icon(prefixIcon,
                      color: MyoviaColors.midnight.withValues(alpha: 0.6),
                      size: 20)
                  : null,
              suffixIcon: suffix,
              border: InputBorder.none,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
        ),
      ],
    );
  }
}

class MyoviaLogo extends StatelessWidget {
  final double size;
  final bool showText;

  const MyoviaLogo({super.key, this.size = 110, this.showText = true});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: Size(size, size * 0.58),
          painter: _MyoviaLogoPainter(),
        ),
        if (showText) ...[
          const SizedBox(height: 12),
          Text(
            'myovia',
            style: TextStyle(
              fontSize: size * 0.30,
              fontWeight: FontWeight.w800,
              color: MyoviaColors.midnight,
              letterSpacing: -0.5,
              height: 1.0,
            ),
          ),
        ],
      ],
    );
  }
}

class _MyoviaLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final strokeWidth = w * 0.09;

    final bluePaint = Paint()
      ..color = MyoviaColors.midnight
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final bluePath = Path();
    bluePath.moveTo(w * 0.08, h * 0.88);
    bluePath.cubicTo(
        w * 0.06, h * 0.05, w * 0.42, h * 0.05, w * 0.50, h * 0.68);
    bluePath.cubicTo(
        w * 0.58, h * 0.05, w * 0.94, h * 0.05, w * 0.92, h * 0.80);
    canvas.drawPath(bluePath, bluePaint);

    final coralPaint = Paint()
      ..color = MyoviaColors.chair
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth * 0.72
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final coralPath = Path();
    coralPath.moveTo(w * 0.20, h * 0.80);
    coralPath.cubicTo(
        w * 0.22, h * 0.25, w * 0.44, h * 0.25, w * 0.50, h * 0.70);
    coralPath.cubicTo(
        w * 0.56, h * 0.25, w * 0.78, h * 0.25, w * 0.80, h * 0.80);
    canvas.drawPath(coralPath, coralPaint);

    final haloPaint = Paint()
      ..color = MyoviaColors.chair.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final dotPaint = Paint()
      ..color = MyoviaColors.chair
      ..style = PaintingStyle.fill;

    final center = Offset(w * 0.90, h * 0.78);
    canvas.drawCircle(center, w * 0.08, haloPaint);
    canvas.drawCircle(center, w * 0.045, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
