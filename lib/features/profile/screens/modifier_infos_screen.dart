import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/constants/myovia_colors.dart';
import '../../../core/models/models.dart';
import '../../../shared/widgets/common.dart';

/// Modifier mes informations — Nom, e-mail, téléphone (facultatif), date de naissance (design doc §2.4).
class ModifierInfosScreen extends ConsumerStatefulWidget {
  const ModifierInfosScreen({super.key});

  @override
  ConsumerState<ModifierInfosScreen> createState() =>
      _ModifierInfosScreenState();
}

class _ModifierInfosScreenState extends ConsumerState<ModifierInfosScreen> {
  late final TextEditingController _nom;
  late final TextEditingController _email;
  late final TextEditingController _tel;
  late final TextEditingController _dateController;
  DateTime? _naissance;
  bool _chargement = false;

  String _formatDate(DateTime? d) {
    if (d == null) return '';
    return '${d.day.toString().padLeft(2, '0')} / ${d.month.toString().padLeft(2, '0')} / ${d.year}';
  }

  @override
  void initState() {
    super.initState();
    final u = ref.read(utilisateurProvider).value;
    _nom = TextEditingController(text: u?.nom.trim() ?? '');
    _email = TextEditingController(text: u?.email.trim() ?? '');
    _tel = TextEditingController(text: u?.telephone.trim() ?? '');
    _naissance = u?.dateNaissance;
    _dateController = TextEditingController(text: _formatDate(_naissance));
  }

  @override
  void dispose() {
    _nom.dispose();
    _email.dispose();
    _tel.dispose();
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
        _dateController.text = _formatDate(d);
      });
    }
  }

  Future<void> _enregistrer() async {
    if (_nom.text.trim().isEmpty || _email.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez renseigner votre nom et votre e-mail.')),
      );
      return;
    }
    setState(() => _chargement = true);
    try {
      final repo = ref.read(repositoryProvider);
      final actuel = await repo.utilisateurActuel();
      if (actuel != null) {
        await repo.majProfil(Utilisateur(
          uid: actuel.uid,
          nom: _nom.text.trim(),
          email: _email.text.trim(),
          telephone: _tel.text.trim(),
          dateNaissance: _naissance,
          consentementIA: actuel.consentementIA,
        ));
        ref.invalidate(utilisateurProvider);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Informations enregistrées')),
        );
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) setState(() => _chargement = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final u = ref.watch(utilisateurProvider).value;
    final initiales = u?.initiales ?? 'MY';
    final idPatient = u?.idPatient.isNotEmpty == true ? u!.idPatient : '#MY-00000';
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
            const SizedBox(height: 16),

            const Text(
              'Modifier mes informations',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: MyoviaColors.midnight,
              ),
            ),
            const SizedBox(height: 20),

            // Avatar & Patient ID
            Center(
              child: Column(
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: MyoviaColors.chair.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: MyoviaColors.chair.withValues(alpha: 0.35),
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      initiales,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: MyoviaColors.chairProfonde,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Patient ID: $idPatient',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: MyoviaColors.texteSecondaire,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Card: Coordonnées
            Carte(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.badge_outlined, size: 18, color: MyoviaColors.midnight),
                      const SizedBox(width: 8),
                      const Text(
                        'Coordonnées',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: MyoviaColors.midnight,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Nom complet
                  ChampSaisie(
                    label: 'NOM COMPLET',
                    controller: _nom,
                    prefixIcon: Icons.person_outline_rounded,
                    hint: 'Votre nom complet',
                  ),
                  const SizedBox(height: 16),

                  // Adresse e-mail
                  // Lecture seule : changer ce champ ne changeait pas
                  // l'e-mail de connexion Firebase Auth.
                  ChampSaisie(
                    label: 'ADRESSE E-MAIL',
                    controller: _email,
                    readOnly: true,
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: Icons.mail_outline_rounded,
                    hint: 'nom@exemple.com',
                  ),
                  const SizedBox(height: 16),

                  // Téléphone (with badge Facultatif ensuring no wrapping - spec fix #4)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'TÉLÉPHONE',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: MyoviaColors.midnight,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: MyoviaColors.os.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'Facultatif',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: MyoviaColors.texteSecondaire,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Container(
                        decoration: BoxDecoration(
                          color: MyoviaColors.blanc,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: MyoviaColors.os, width: 1),
                        ),
                        child: TextField(
                          controller: _tel,
                          keyboardType: TextInputType.phone,
                          style: const TextStyle(fontSize: 14, color: MyoviaColors.midnight),
                          decoration: InputDecoration(
                            hintText: 'Votre numéro',
                            hintStyle: TextStyle(
                              fontSize: 14,
                              color: MyoviaColors.texteSecondaire.withValues(alpha: 0.6),
                            ),
                            prefixIcon: Icon(
                              Icons.phone_outlined,
                              color: MyoviaColors.midnight.withValues(alpha: 0.6),
                              size: 20,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Date de naissance
                  ChampSaisie(
                    label: 'DATE DE NAISSANCE',
                    controller: _dateController,
                    readOnly: true,
                    onTap: _choisirDate,
                    prefixIcon: Icons.calendar_today_outlined,
                    hint: 'JJ / MM / AAAA',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Enregistrer button
            BoutonPrincipal(
              'Enregistrer',
              chargement: _chargement,
              onPressed: _enregistrer,
            ),
            const SizedBox(height: 12),

            Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  'Annuler',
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
    );
  }
}
