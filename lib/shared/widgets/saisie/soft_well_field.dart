import 'package:flutter/material.dart';

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';

/// Champ de saisie « Soft-Well » du design system.
///
/// Fond uni sans bordure au repos, bordure 2 px `primary` au focus. Les
/// maquettes ajoutent au focus une translation de −2 px et une ombre verte
/// discrète : l'effet est reproduit ici.
///
/// Le libellé est posé au-dessus du champ en `label-caps`, conformément à
/// l'écran « Publier un don ».
class SoftWellField extends StatefulWidget {
  const SoftWellField({
    required this.libelle,
    this.controller,
    this.indication,
    this.icone,
    this.suffixe,
    this.lignes = 1,
    this.typeClavier,
    this.validateur,
    this.onChange,
    this.actif = true,
    this.lectureSeule = false,
    this.onTap,
    super.key,
  });

  /// Libellé affiché au-dessus du champ, rendu en capitales.
  final String libelle;

  final TextEditingController? controller;
  final String? indication;
  final IconData? icone;

  /// Élément aligné à droite dans le champ — par exemple le bouton
  /// « Ma position » de l'écran de publication.
  final Widget? suffixe;

  final int lignes;
  final TextInputType? typeClavier;
  final String? Function(String?)? validateur;
  final ValueChanged<String>? onChange;
  final bool actif;

  /// Champ non éditable au clavier mais toujours interactif — utilisé pour
  /// les sélecteurs (date, catégorie) qui ouvrent une feuille au tap.
  final bool lectureSeule;

  final VoidCallback? onTap;

  @override
  State<SoftWellField> createState() => _SoftWellFieldState();
}

class _SoftWellFieldState extends State<SoftWellField> {
  late final FocusNode _focus;
  bool _aLeFocus = false;

  @override
  void initState() {
    super.initState();
    _focus = FocusNode()..addListener(_surChangementFocus);
  }

  void _surChangementFocus() {
    if (_aLeFocus == _focus.hasFocus) return;
    setState(() => _aLeFocus = _focus.hasFocus);
  }

  @override
  void dispose() {
    _focus
      ..removeListener(_surChangementFocus)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final couleurs = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.libelle.toUpperCase(),
          style: AppTypography.labelCaps.copyWith(
            color: couleurs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(0, _aLeFocus ? -2 : 0, 0),
          decoration: BoxDecoration(
            borderRadius: AppRadius.buttonRadius,
            boxShadow: _aLeFocus
                ? [
                    BoxShadow(
                      color: couleurs.primary.withValues(alpha: 0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : const [],
          ),
          child: TextFormField(
            controller: widget.controller,
            focusNode: _focus,
            enabled: widget.actif,
            readOnly: widget.lectureSeule,
            onTap: widget.onTap,
            maxLines: widget.lignes,
            minLines: widget.lignes,
            keyboardType: widget.typeClavier,
            validator: widget.validateur,
            onChanged: widget.onChange,
            style: AppTypography.bodyLg.copyWith(color: couleurs.onSurface),
            decoration: InputDecoration(
              hintText: widget.indication,
              fillColor: AppTheme.fondChamp(couleurs),
              prefixIcon: widget.icone == null
                  ? null
                  : Icon(widget.icone, color: couleurs.primary),
              suffixIcon: widget.suffixe,
              // Les icônes de préfixe/suffixe doivent rester dans la cible
              // tactile sans écraser le texte.
              prefixIconConstraints: const BoxConstraints(
                minWidth: 48,
                minHeight: 48,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
