import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/constants/myovia_colors.dart';
import '../../../core/router/routes.dart';
import '../../../shared/widgets/common.dart';

class ConnexionScreen extends ConsumerStatefulWidget {
  const ConnexionScreen({super.key});

  @override
  ConsumerState<ConnexionScreen> createState() => _ConnexionScreenState();
}

class _ConnexionScreenState extends ConsumerState<ConnexionScreen> {
  final _email = TextEditingController();
  final _mdp = TextEditingController();
  bool _masquerMdp = true;
  bool _souvenir = false;
  bool _chargement = false;
  String? _erreur;

  @override
  void dispose() {
    _email.dispose();
    _mdp.dispose();
    super.dispose();
  }

  Future<void> _valider() async {
    if (_email.text.trim().isEmpty || _mdp.text.isEmpty) {
      setState(() =>
          _erreur = 'Veuillez saisir votre e-mail et votre mot de passe.');
      return;
    }
    setState(() {
      _chargement = true;
      _erreur = null;
    });
    try {
      final outcome = await ref
          .read(repositoryProvider)
          .connexion(_email.text.trim(), _mdp.text);
      if (!mounted) return;
      if (!outcome.ok) {
        setState(() {
          _erreur = outcome.erreur;
          _chargement = false;
        });
        return;
      }
      await ref.read(settingsServiceProvider).setSeSouvenirDeMoi(_souvenir);
      if (mounted) context.go(RouteNames.accueil);
    } finally {
      if (mounted) setState(() => _chargement = false);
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
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: MyoviaColors.os.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: MyoviaColors.midnight,
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  MyoviaColors.midnight.withValues(alpha: 0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Text(
                          'Se connecter',
                          style: TextStyle(
                            color: MyoviaColors.blanc,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: () => context.go(RouteNames.inscription),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          alignment: Alignment.center,
                          child: Text(
                            'Créer un compte',
                            style: TextStyle(
                              color:
                                  MyoviaColors.midnight.withValues(alpha: 0.65),
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),
              ChampSaisie(
                label: 'Adresse e-mail',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.mail_outline_rounded,
                hint: 'nom@exemple.com',
              ),
              const SizedBox(height: 18),
              ChampSaisie(
                label: 'Mot de passe',
                controller: _mdp,
                obscureText: _masquerMdp,
                prefixIcon: Icons.lock_outline_rounded,
                hint: '•••••••••••••',
                suffix: IconButton(
                  icon: Icon(
                    _masquerMdp
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: MyoviaColors.texteSecondaire,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _masquerMdp = !_masquerMdp),
                ),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: InkWell(
                  onTap: () => context.push(RouteNames.motDePasseOublie),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      'Mot de passe oublié ?',
                      style: TextStyle(
                        color: MyoviaColors.chairProfonde,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              InkWell(
                onTap: () => setState(() => _souvenir = !_souvenir),
                borderRadius: BorderRadius.circular(8),
                child: Row(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color:
                            _souvenir ? MyoviaColors.chair : MyoviaColors.blanc,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color:
                              _souvenir ? MyoviaColors.chair : MyoviaColors.os,
                          width: 1.5,
                        ),
                      ),
                      child: _souvenir
                          ? const Icon(Icons.check,
                              size: 14, color: MyoviaColors.blanc)
                          : null,
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Se souvenir de moi',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: MyoviaColors.midnight,
                      ),
                    ),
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
              const SizedBox(height: 36),
              BoutonPrincipal(
                'Se connecter',
                chargement: _chargement,
                onPressed: _valider,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
