import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/constants/myovia_colors.dart';
import '../../../core/router/routes.dart';
import '../../../shared/widgets/common.dart';

/// Modifier le mot de passe — 3 champs et critères de sécurité (design doc §2.4).
class ModifierMotDePasseScreen extends ConsumerStatefulWidget {
  const ModifierMotDePasseScreen({super.key});

  @override
  ConsumerState<ModifierMotDePasseScreen> createState() =>
      _ModifierMotDePasseScreenState();
}

class _ModifierMotDePasseScreenState
    extends ConsumerState<ModifierMotDePasseScreen> {
  final _actuel = TextEditingController();
  final _nouveau = TextEditingController();
  final _confirmation = TextEditingController();
  bool _masquerActuel = true;
  bool _masquerNouveau = true;
  bool _masquerConf = true;
  bool _chargement = false;
  String? _erreur;

  @override
  void dispose() {
    _actuel.dispose();
    _nouveau.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  bool get _critere8 => _nouveau.text.length >= 8;
  bool get _critereMajChiffre =>
      _nouveau.text.contains(RegExp(r'[A-Z]')) &&
      _nouveau.text.contains(RegExp(r'[0-9]'));
  bool get _critereSpecial =>
      _nouveau.text.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));

  Future<void> _enregistrer() async {
    if (_nouveau.text != _confirmation.text) {
      setState(() => _erreur = 'Les mots de passe ne correspondent pas.');
      return;
    }
    // Les 3 criteres affiches a l'ecran sont tous obligatoires.
    if (!_critere8 || !_critereMajChiffre || !_critereSpecial) {
      setState(() => _erreur =
          'Le mot de passe doit contenir au moins 8 caractères, une majuscule, un chiffre et un caractère spécial.');
      return;
    }
    if (_nouveau.text == _actuel.text) {
      setState(() => _erreur =
          'Le nouveau mot de passe doit être différent de l\'actuel.');
      return;
    }
    setState(() {
      _chargement = true;
      _erreur = null;
    });

    final ok = await ref.read(repositoryProvider).changerMotDePasse(
          actuel: _actuel.text,
          nouveau: _nouveau.text,
        );
    if (!mounted) return;
    if (!ok) {
      setState(() {
        _erreur =
            'Mot de passe actuel incorrect, ou connexion impossible. Réessayez.';
        _chargement = false;
      });
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mot de passe modifié avec succès.')));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyoviaColors.creme,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: MyoviaSpace.page, vertical: 12),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: const BoutonRetour(),
            ),
            const SizedBox(height: 24),

            const Text(
              'Modifier le mot de passe',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: MyoviaColors.midnight,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Choisissez un mot de passe robuste pour protéger vos données de santé et vos suivis cliniques.',
              style: TextStyle(
                fontSize: 13.5,
                color: MyoviaColors.texteSecondaire,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 24),

            // Card: 3 Fields
            Carte(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Mot de passe actuel',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: MyoviaColors.midnight,
                        ),
                      ),
                      InkWell(
                        onTap: () => context.push(RouteNames.motDePasseOublie),
                        child: const Text(
                          'Mot de passe oublié ?',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: MyoviaColors.chairProfonde,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Container(
                    decoration: BoxDecoration(
                      color: MyoviaColors.creme.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: MyoviaColors.os),
                    ),
                    child: TextField(
                      controller: _actuel,
                      obscureText: _masquerActuel,
                      autofillHints: const [AutofillHints.password],
                      enableSuggestions: false,
                      autocorrect: false,
                      decoration: InputDecoration(
                        hintText: '•••••••••••••',
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _masquerActuel ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                            size: 20,
                            color: MyoviaColors.texteSecondaire,
                          ),
                          onPressed: () => setState(() => _masquerActuel = !_masquerActuel),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  ChampSaisie(
                    label: 'Nouveau mot de passe',
                    controller: _nouveau,
                    obscureText: _masquerNouveau,
                    // "new-password" : le navigateur ne colle pas l'ancien mot de passe
                    autofillHints: const [AutofillHints.newPassword],
                    onChanged: (_) => setState(() {}),
                    hint: '••••••••',
                    suffix: IconButton(
                      icon: Icon(
                        _masquerNouveau ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        size: 20,
                        color: MyoviaColors.texteSecondaire,
                      ),
                      onPressed: () => setState(() => _masquerNouveau = !_masquerNouveau),
                    ),
                  ),
                  const SizedBox(height: 18),

                  ChampSaisie(
                    label: 'Confirmer le nouveau mot de passe',
                    controller: _confirmation,
                    obscureText: _masquerConf,
                    autofillHints: const [AutofillHints.newPassword],
                    hint: '••••••••',
                    suffix: IconButton(
                      icon: Icon(
                        _masquerConf ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        size: 20,
                        color: MyoviaColors.texteSecondaire,
                      ),
                      onPressed: () => setState(() => _masquerConf = !_masquerConf),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Card: Critères de sécurité
            Carte(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'CRITÈRES DE SÉCURITÉ',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: MyoviaColors.midnight,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _critereLigne('Au moins 8 caractères', _critere8),
                  const SizedBox(height: 8),
                  _critereLigne('Au moins une majuscule et un chiffre', _critereMajChiffre),
                  const SizedBox(height: 8),
                  _critereLigne('Au moins un caractère spécial', _critereSpecial),
                ],
              ),
            ),

            if (_erreur != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: MyoviaColors.chairClair,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _erreur!,
                  style: const TextStyle(color: MyoviaColors.erreur, fontSize: 13),
                ),
              ),
            ],

            const SizedBox(height: 28),

            BoutonPrincipal(
              'Enregistrer le mot de passe',
              chargement: _chargement,
              onPressed: _enregistrer,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _critereLigne(String texte, bool valide) {
    return Row(
      children: [
        Icon(
          valide ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
          size: 16,
          color: valide ? MyoviaColors.chair : MyoviaColors.texteSecondaire,
        ),
        const SizedBox(width: 8),
        Text(
          texte,
          style: TextStyle(
            fontSize: 13,
            color: valide ? MyoviaColors.midnight : MyoviaColors.texteSecondaire,
            fontWeight: valide ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
