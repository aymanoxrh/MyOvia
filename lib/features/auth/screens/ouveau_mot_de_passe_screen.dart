import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/constants/myovia_colors.dart';
import '../../../core/router/routes.dart';
import '../../../shared/widgets/common.dart';

class NouveauMotDePasseScreen extends ConsumerStatefulWidget {
  const NouveauMotDePasseScreen({super.key});

  @override
  ConsumerState<NouveauMotDePasseScreen> createState() =>
      _NouveauMotDePasseScreenState();
}

class _NouveauMotDePasseScreenState
    extends ConsumerState<NouveauMotDePasseScreen> {
  final _mdp1 = TextEditingController();
  final _mdp2 = TextEditingController();
  bool _masquer1 = true;
  bool _masquer2 = true;
  bool _chargement = false;
  String? _erreur;

  @override
  void dispose() {
    _mdp1.dispose();
    _mdp2.dispose();
    super.dispose();
  }

  bool get _critere8 => _mdp1.text.length >= 8;
  bool get _critereMajChiffre =>
      _mdp1.text.contains(RegExp(r'[A-Z]')) &&
      _mdp1.text.contains(RegExp(r'[0-9]'));
  bool get _critereSpecial =>
      _mdp1.text.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));

  Future<void> _enregistrer() async {
    if (_mdp1.text != _mdp2.text) {
      setState(() => _erreur = 'Les mots de passe ne correspondent pas.');
      return;
    }
    if (!_critere8 || !_critereMajChiffre) {
      setState(() => _erreur =
          'Le mot de passe doit contenir au moins 8 caractères, une majuscule et un chiffre.');
      return;
    }
    setState(() {
      _chargement = true;
      _erreur = null;
    });

    try {
      final repo = ref.read(repositoryProvider);
      await repo.changerMotDePasse(nouveau: _mdp1.text);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Mot de passe mis à jour avec succès.'),
      ));
      context.go(RouteNames.connexion);
    } catch (_) {
      if (mounted) {
        setState(() {
          _erreur = 'Erreur lors de la mise à jour. Réessayez.';
          _chargement = false;
        });
      }
    }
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
              Text('Nouveau mot de passe',
                  style: MyoviaText.titreEcran(context)),
              const SizedBox(height: 8),
              Text(
                'Choisissez un mot de passe robuste pour protéger vos données de santé.',
                style: MyoviaText.corps(context).copyWith(
                  color: MyoviaColors.texteSecondaire,
                  fontSize: 14,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 28),
              Carte(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ChampSaisie(
                      label: 'NOUVEAU MOT DE PASSE',
                      controller: _mdp1,
                      obscureText: _masquer1,
                      onChanged: (_) => setState(() {}),
                      prefixIcon: Icons.lock_outline_rounded,
                      hint: '•••••••••••••',
                      suffix: IconButton(
                        icon: Icon(
                          _masquer1
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: MyoviaColors.texteSecondaire,
                          size: 20,
                        ),
                        onPressed: () => setState(() => _masquer1 = !_masquer1),
                      ),
                    ),
                    const SizedBox(height: 18),
                    ChampSaisie(
                      label: 'CONFIRMER LE MOT DE PASSE',
                      controller: _mdp2,
                      obscureText: _masquer2,
                      prefixIcon: Icons.lock_outline_rounded,
                      hint: '•••••••••••••',
                      suffix: IconButton(
                        icon: Icon(
                          _masquer2
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: MyoviaColors.texteSecondaire,
                          size: 20,
                        ),
                        onPressed: () => setState(() => _masquer2 = !_masquer2),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Carte(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.shield_outlined,
                            size: 18, color: MyoviaColors.midnight),
                        const SizedBox(width: 8),
                        const Text(
                          'CRITÈRES DE SÉCURITÉ',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: MyoviaColors.midnight,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _critereLigne('Au moins 8 caractères', _critere8),
                    const SizedBox(height: 10),
                    _critereLigne('Au moins une majuscule et un chiffre',
                        _critereMajChiffre),
                    const SizedBox(height: 10),
                    _critereLigne(
                        'Au moins un caractère spécial', _critereSpecial,
                        optionnel: true),
                  ],
                ),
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
              const SizedBox(height: 32),
              BoutonPrincipal(
                'Enregistrer',
                chargement: _chargement,
                onPressed: _enregistrer,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _critereLigne(String texte, bool valide, {bool optionnel = false}) {
    return Row(
      children: [
        Icon(
          valide
              ? Icons.check_circle_rounded
              : Icons.radio_button_unchecked_rounded,
          size: 16,
          color: valide ? MyoviaColors.succes : MyoviaColors.texteSecondaire,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            texte,
            style: TextStyle(
              fontSize: 13,
              color:
                  valide ? MyoviaColors.midnight : MyoviaColors.texteSecondaire,
              fontWeight: valide ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: valide
                ? MyoviaColors.succesClair
                : (optionnel
                    ? MyoviaColors.os.withValues(alpha: 0.5)
                    : MyoviaColors.chairClair),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            valide ? 'Valide' : (optionnel ? 'Optionnel' : 'Requis'),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: valide
                  ? MyoviaColors.succes
                  : (optionnel
                      ? MyoviaColors.texteSecondaire
                      : MyoviaColors.chairProfonde),
            ),
          ),
        ),
      ],
    );
  }
}
