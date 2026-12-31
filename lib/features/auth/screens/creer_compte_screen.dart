import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/constants/myovia_colors.dart';
import '../../../core/router/routes.dart';
import '../../../shared/widgets/common.dart';

class CreerCompteScreen extends ConsumerStatefulWidget {
  const CreerCompteScreen({super.key});

  @override
  ConsumerState<CreerCompteScreen> createState() => _CreerCompteScreenState();
}

class _CreerCompteScreenState extends ConsumerState<CreerCompteScreen> {
  final _nom = TextEditingController();
  final _email = TextEditingController();
  final _tel = TextEditingController();
  final _mdp = TextEditingController();
  final _dateController = TextEditingController();
  DateTime? _naissance;
  bool _masquerMdp = true;
  bool _chargement = false;
  String? _erreur;

  @override
  void dispose() {
    _nom.dispose();
    _email.dispose();
    _tel.dispose();
    _mdp.dispose();
    _dateController.dispose();
    super.dispose();
  }

  bool get _mdpValide =>
      _mdp.text.length >= 8 &&
      _mdp.text.contains(RegExp(r'[A-Z]')) &&
      _mdp.text.contains(RegExp(r'[0-9]'));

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

  Future<void> _valider() async {
    if (_nom.text.trim().isEmpty || _email.text.trim().isEmpty || !_mdpValide) {
      setState(() => _erreur =
          'Vérifiez vos informations (mot de passe : 8 caractères, 1 majuscule, 1 chiffre).');
      return;
    }
    if (_naissance == null) {
      setState(() => _erreur = 'Veuillez choisir votre date de naissance.');
      return;
    }
    setState(() {
      _chargement = true;
      _erreur = null;
    });
    try {
      final outcome = await ref.read(repositoryProvider).inscription(
            nom: _nom.text.trim(),
            email: _email.text.trim(),
            motDePasse: _mdp.text,
            dateNaissance: _naissance,
            telephone: _tel.text.trim(),
          );
      if (!mounted) return;
      if (!outcome.ok) {
        setState(() {
          _erreur = outcome.erreur;
          _chargement = false;
        });
        return;
      }
      context.go(RouteNames.accueil);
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

              // Segmented top toggle: [ Se connecter ]  [ Créer un compte ]
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: MyoviaColors.os.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => context.go(RouteNames.connexion),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          alignment: Alignment.center,
                          child: Text(
                            'Se connecter',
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
                          'Créer un compte',
                          style: TextStyle(
                            color: MyoviaColors.blanc,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),
              ChampSaisie(
                label: 'Nom complet',
                controller: _nom,
                prefixIcon: Icons.person_outline_rounded,
                hint: 'ex. Thomas Martin',
              ),

              const SizedBox(height: 16),
              ChampSaisie(
                label: 'Adresse e-mail',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.mail_outline_rounded,
                hint: 'nom@exemple.com',
              ),

              const SizedBox(height: 16),
              ChampSaisie(
                label: 'Téléphone (facultatif)',
                controller: _tel,
                keyboardType: TextInputType.phone,
                prefixIcon: Icons.phone_outlined,
                hint: 'Ex. +212 6 00 00 00 00',
              ),

              const SizedBox(height: 16),
              ChampSaisie(
                label: 'Date de naissance',
                controller: _dateController,
                readOnly: true,
                onTap: _choisirDate,
                prefixIcon: Icons.calendar_today_outlined,
                hint: 'JJ / MM / AAAA',
              ),

              const SizedBox(height: 16),
              ChampSaisie(
                label: 'Mot de passe',
                controller: _mdp,
                obscureText: _masquerMdp,
                prefixIcon: Icons.lock_outline_rounded,
                hint: 'secretPassword123',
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
                'Créer un compte',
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
