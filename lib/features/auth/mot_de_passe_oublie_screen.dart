import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/constants/myovia_colors.dart';
import '../../../core/router/routes.dart';
import '../../../shared/widgets/common.dart';

class MotDePasseOublieScreen extends ConsumerStatefulWidget {
  const MotDePasseOublieScreen({super.key});

  @override
  ConsumerState<MotDePasseOublieScreen> createState() =>
      _MotDePasseOublieScreenState();
}

class _MotDePasseOublieScreenState
    extends ConsumerState<MotDePasseOublieScreen> {
  final _email = TextEditingController();
  final _dateController = TextEditingController();
  DateTime? _naissance;
  bool _chargement = false;
  String? _erreur;

  @override
  void dispose() {
    _email.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _choisirDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _naissance ?? DateTime(1990),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context)
              .colorScheme
              .copyWith(primary: MyoviaColors.chair),
        ),
        child: child!,
      ),
    );
    if (d != null) {
      setState(() {
        _naissance = d;
        _dateController.text =
            '${d.day.toString().padLeft(2, '0')} / ${d.month.toString().padLeft(2, '0')} / ${d.year}';
      });
    }
  }

  Future<void> _continuer() async {
    setState(() {
      _chargement = true;
      _erreur = null;
    });

    final repo = ref.read(repositoryProvider);
    final ok = await repo.reinitialiserMotDePasse(_email.text.trim());
    if (!mounted) return;
    if (!ok) {
      setState(() {
        _erreur =
            'Aucun compte trouvé avec cet e-mail et cette date de naissance.';
        _chargement = false;
      });
      return;
    }
    context.go(RouteNames.nouveauMotDePasse);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyoviaColors.creme,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: MyoviaSpace.page),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: const BoutonRetour(),
              ),
              const SizedBox(height: 36),
              Text(
                'Mot de passe oublié ?',
                style: MyoviaText.titreEcran(context),
              ),
              const SizedBox(height: 8),
              Text(
                'Entrez votre e-mail et votre date de naissance pour choisir un nouveau mot de passe.',
                style: MyoviaText.corps(context).copyWith(
                  color: MyoviaColors.texteSecondaire,
                  fontSize: 14,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 32),
              ChampSaisie(
                label: 'ADRESSE E-MAIL',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.mail_outline_rounded,
                hint: 'nom@exemple.com',
              ),
              const SizedBox(height: 20),
              ChampSaisie(
                label: 'DATE DE NAISSANCE',
                controller: _dateController,
                readOnly: true,
                onTap: _choisirDate,
                prefixIcon: Icons.calendar_today_outlined,
                hint: 'JJ / MM / AAAA',
              ),
              if (_erreur != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: MyoviaColors.chairClair,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _erreur!,
                    style: const TextStyle(
                        color: MyoviaColors.erreur, fontSize: 13),
                  ),
                ),
              ],
              const SizedBox(height: 36),
              BoutonPrincipal(
                'Continuer',
                chargement: _chargement,
                onPressed: _continuer,
              ),
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: () => context.go(RouteNames.connexion),
                  child: const Text(
                    'Retour à la connexion',
                    style: TextStyle(
                      color: MyoviaColors.chairProfonde,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
