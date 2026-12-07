# Étape 21 : Widgets Métier Éolien, Compte à Rebours et Boussole `CustomPainter`

Dans cette dernière étape du **Jour 5**, nous créons tous les widgets spécialisés propres au domaine de l'énergie éolienne. Vous allez y découvrir des techniques Flutter très formatrices :
- Composition de cartes métier (`TurbineCard`, `TotalPowerCard`, `MetricCard1`).
- Accessibilité avec `Semantics` (`CodeBoxes`).
- Gestion de `Timer.periodic`, cycle de vie `didUpdateWidget`/`dispose`, et syntaxe moderne Dart 3 (*Records* et *switch expressions*) dans `PairingStatusCard`.
- Dessin vectoriel 2D personnalisé avec `CustomPainter` et trigonométrie dans `OrientationCard` !

---

## 1. Indicateurs et Cartes de Monitoring

### A. Badge de statut (`turbine_status_indicator.dart`)
Créez [lib/features/ui/core/widgets/turbine_status_indicator.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/core/widgets/turbine_status_indicator.dart) :

```dart
import 'package:flutter/material.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';

class TurbineStatusIndicator extends StatelessWidget {
  final String label;
  final bool online;
  final Color _background;
  final Color _foreground;

  const TurbineStatusIndicator({
    super.key,
    this.label = "",
    this.online = false,
  })  : _background = online ? DefaultColors.successBg : const Color(0xFFE8ECEC),
        _foreground = online ? DefaultColors.successFg : const Color(0xFF3B4F52);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: _foreground,
        ),
      ),
    );
  }
}
```
*Remarquez la **liste d'initialisation** (`: _background = ...`) après le constructeur : elle permet de calculer des champs `final` tout en conservant un constructeur `const` !*

### B. Indicateurs chiffrés (`metric_indicator.dart` et `metric_cards.dart`)
Créez [lib/features/ui/core/widgets/metric_indicator.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/core/widgets/metric_indicator.dart) :

```dart
import 'package:flutter/material.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';

class MetricIndicator extends StatelessWidget {
  final String label;
  final String value;
  const MetricIndicator({super.key, this.label = "", this.value = ""});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: DefaultColors.muted)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
      ],
    );
  }
}
```

Créez [lib/features/ui/core/widgets/metric_cards.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/core/widgets/metric_cards.dart) :

```dart
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';
import 'package:windenergy/features/ui/core/widgets/custom_card.dart';

class MetricCard1 extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  const MetricCard1({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.inter(fontSize: 13, color: DefaultColors.muted)),
          const SizedBox(height: 4),
          Text(value, style: GoogleFonts.inter(fontSize: 30, fontWeight: FontWeight.w700)),
          Text(unit, style: GoogleFonts.inter(fontSize: 13, color: DefaultColors.muted)),
        ],
      ),
    );
  }
}
```

### C. Carte de Puissance Totale (`total_power_card.dart`) et Carte Éolienne (`turbine_card.dart`)
Créez [lib/features/ui/core/widgets/total_power_card.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/core/widgets/total_power_card.dart) :

```dart
import 'package:flutter/material.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';
import 'package:windenergy/features/ui/core/ui_utils/ui_utils.dart';

class TotalPowerCard extends StatelessWidget {
  final double kw;
  const TotalPowerCard({super.key, this.kw = 0});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: DefaultColors.ink,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total power at this moment',
            style: TextStyle(fontSize: 13, color: Color(0xFFB9D4D6)),
          ),
          const SizedBox(height: 4),
          Text(
            '${UiUtils.fmtNum(kw)} kW',
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
```

Créez [lib/features/ui/core/widgets/turbine_card.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/core/widgets/turbine_card.dart) :

```dart
import 'package:flutter/material.dart';
import 'package:windenergy/features/domain/entities/telemetry.dart';
import 'package:windenergy/features/domain/entities/turbine.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';
import 'package:windenergy/features/ui/core/ui_utils/ui_utils.dart';
import 'package:windenergy/features/ui/core/widgets/custom_card.dart';
import 'package:windenergy/features/ui/core/widgets/metric_indicator.dart';
import 'package:windenergy/features/ui/core/widgets/turbine_status_indicator.dart';

class TurbineCard extends StatelessWidget {
  final Turbine turbine;
  final Telemetry telemetry;
  final void Function()? onTap;

  const TurbineCard({
    super.key,
    this.onTap,
    required this.turbine,
    required this.telemetry,
  });

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      turbine.customName,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'N° ${turbine.serialNumber}',
                      style: const TextStyle(fontSize: 13, color: DefaultColors.muted),
                    ),
                  ],
                ),
              ),
              TurbineStatusIndicator(
                label: turbine.statusDesc,
                online: turbine.isOnline,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: MetricIndicator(
                  label: 'Puissance',
                  value: '${UiUtils.fmtNum(telemetry.powerW)} kW',
                ),
              ),
              Expanded(
                child: MetricIndicator(
                  label: 'Rotation',
                  value: '${telemetry.rotationRpm.round()} tr/min',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
```

---

## 2. Widgets du Flux d'Appairage Sécurisé

### A. Cases du code 10 caractères (`code_boxes.dart`)
Créez [lib/features/ui/core/widgets/code_boxes.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/core/widgets/code_boxes.dart) :

```dart
import 'package:flutter/material.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';

class CodeBoxes extends StatelessWidget {
  final String code;
  final bool dimmed;

  const CodeBoxes({super.key, required this.code, required this.dimmed});

  @override
  Widget build(BuildContext context) {
    final chars = code.split('');
    Widget row(List<String> part) => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < part.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Container(
            width: 52,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: DefaultColors.border),
            ),
            child: Text(
              part[i],
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: dimmed ? DefaultColors.border : DefaultColors.ink,
              ),
            ),
          ),
        ],
      ],
    );

    return Semantics(
      label: 'Security code : ${chars.join(' ')}',
      child: ExcludeSemantics(
        child: Column(
          children: [
            row(chars.take(5).toList()),
            const SizedBox(height: 8),
            row(chars.skip(5).toList()),
          ],
        ),
      ),
    );
  }
}
```
> [!TIP]
> **Pourquoi `Semantics` + `ExcludeSemantics` ?**  
> Pour l'accessibilité (lecteurs d'écran TalkBack / VoiceOver) : au lieu de lire 10 cases séparées de manière confuse, `Semantics` fait lire tout le code clairement lettre par lettre (`"Security code : O L B M 1 ..."`), tandis que `ExcludeSemantics` évite de relire chaque case individuelle.

### B. Étape de progression (`pairing_step.dart`)
Créez [lib/features/ui/core/widgets/pairing_step.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/core/widgets/pairing_step.dart) :

```dart
import 'package:flutter/material.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';

class PairingStep extends StatelessWidget {
  const PairingStep({
    super.key,
    required this.label,
    this.done = false,
    this.active = false,
    this.last = false,
  });

  final String label;
  final bool done;
  final bool active;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final highlighted = done || active;
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? DefaultColors.accent : Colors.white,
            border: Border.all(
              color: highlighted ? DefaultColors.accent : DefaultColors.border,
              width: 2,
            ),
          ),
          child: done
              ? const Icon(Icons.check, size: 16, color: Colors.white)
              : active
                  ? Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: DefaultColors.accent,
                      ),
                    )
                  : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              color: highlighted ? DefaultColors.ink : DefaultColors.muted,
            ),
          ),
        ),
      ],
    );
  }
}
```

### C. Carte de statut avec Compte à Rebours (`pairing_status_card.dart`)
Créez [lib/features/ui/core/widgets/pairing_status_card.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/core/widgets/pairing_status_card.dart) :

```dart
import 'dart:async';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';
import 'package:windenergy/features/ui/core/widgets/custom_card.dart';

enum PairingState { waiting, validated, expired }

class PairingStatusCard extends StatefulWidget {
  final String code;
  final bool validation;
  final int expiringDelaySec;

  const PairingStatusCard({
    super.key,
    this.validation = false,
    this.expiringDelaySec = 4,
    required this.code,
  });

  @override
  State<PairingStatusCard> createState() => _PairingStatusCardState();
}

class _PairingStatusCardState extends State<PairingStatusCard> {
  int currentDelaySec = 0;
  Timer? _timer;
  PairingState _state = PairingState.waiting;

  String _fmtExpiringDelay(int currentDelaySec) {
    final minutes = (currentDelaySec ~/ 60).toString().padLeft(2, '0');
    final seconds = (currentDelaySec % 60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }

  void _start() {
    _timer?.cancel();
    _state = PairingState.waiting;
    _tick();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    currentDelaySec--;
    setState(() {
      currentDelaySec = currentDelaySec.isNegative ? 0 : currentDelaySec;
      if (currentDelaySec == 0 && _state == PairingState.waiting) {
        _state = PairingState.expired;
        _timer?.cancel();
      }
    });
  }

  (String, String, Widget) _content(PairingState state) {
    return switch (state) {
      PairingState.waiting => (
        'En attente de validation…',
        'Code valable encore ${_fmtExpiringDelay(currentDelaySec)}',
        const SizedBox(
          width: 32,
          height: 32,
          child: CircularProgressIndicator(strokeWidth: 4, color: DefaultColors.accent),
        ),
      ),
      PairingState.validated => (
        'Éolienne validée',
        'Association confirmée',
        const Icon(Icons.check_circle, size: 32, color: DefaultColors.accent),
      ),
      PairingState.expired => (
        'Code expiré',
        'Générez un nouveau code pour continuer.',
        const Icon(Icons.timer_off_outlined, size: 32, color: DefaultColors.danger),
      ),
    };
  }

  @override
  void didUpdateWidget(PairingStatusCard old) {
    super.didUpdateWidget(old);
    if (old.code != widget.code && !widget.validation) {
      _start();
    } else if (widget.validation) {
      _timer?.cancel();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    currentDelaySec = widget.expiringDelaySec;
    _start();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.validation && currentDelaySec > 0) {
      _state = PairingState.validated;
    }
    final (String title, String subtitle, Widget leading) = _content(_state);

    return CustomCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(subtitle, style: GoogleFonts.inter(fontSize: 13, color: DefaultColors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

### Concepts avancés à retenir ici :
1. **`Timer.periodic` et `dispose()`** : Toujours annuler un `Timer` dans `dispose()` (`_timer?.cancel()`), sinon il continue de tourner en arrière-plan après avoir quitté la page et provoque une fuite mémoire (*memory leak*) !
2. **`didUpdateWidget`** : Méthode appelée par Flutter quand le widget parent reconstruit `PairingStatusCard` avec de nouvelles propriétés (ici, lorsqu'un nouveau `code` est régénéré).
3. **Dart 3 Records & Switch Expression** : `(String, String, Widget)` retourne 3 valeurs typées d'un coup, déstructurées proprement en une ligne `final (title, subtitle, leading) = _content(_state);` !

---

## 3. La Boussole d'Orientation avec `CustomPainter` (`orientation_card.dart`)

Pour afficher graphiquement l'orientation de la nacelle de l'éolienne et la comparer à la direction du vent, nous utilisons le moteur de dessin 2D bas niveau de Flutter : **`CustomPainter`**.

Créez [lib/features/ui/core/widgets/orientation_card.dart](file:///d:/PROJECT2026/windenergy/lib/features/ui/core/widgets/orientation_card.dart) :

```dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';
import 'package:windenergy/features/ui/core/widgets/custom_card.dart';

class OrientationCard extends StatelessWidget {
  final double? wind;
  final double orientationDeg;
  const OrientationCard({super.key, this.wind, required this.orientationDeg});

  String _compassLabel(double deg) {
    const labels = ['N', 'NE', 'E', 'SE', 'S', 'SO', 'O', 'NO'];
    return labels[((deg % 360) / 45).round() % 8];
  }

  @override
  Widget build(BuildContext context) {
    final gap = wind == null
        ? null
        : (((orientationDeg - wind! + 540) % 360) - 180).abs();
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Wind turbine orientation',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Semantics(
                label:
                    'Compass: wind turbine oriented at ${orientationDeg.round()} degrees, ${_compassLabel(orientationDeg)}',
                child: SizedBox(
                  width: 150,
                  height: 150,
                  child: CustomPaint(
                    painter: _CompassPainter(
                      turbineDeg: orientationDeg,
                      windDeg: wind,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Turbine', style: TextStyle(fontSize: 12, color: DefaultColors.muted)),
                    Text(
                      '${orientationDeg.round()}° ${_compassLabel(orientationDeg)}',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                    ),
                    if (wind != null) ...[
                      const SizedBox(height: 10),
                      const Text('Wind direction', style: TextStyle(fontSize: 12, color: DefaultColors.muted)),
                      Text(
                        '${wind!.round()}° ${_compassLabel(wind!)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: DefaultColors.warning,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Gap : ${gap!.round()}°, ${gap <= 15 ? 'well-aligned' : 'to keep an eye on'}',
                        style: const TextStyle(fontSize: 12, color: DefaultColors.muted),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CompassPainter extends CustomPainter {
  _CompassPainter({required this.turbineDeg, this.windDeg});
  final double turbineDeg;
  final double? windDeg;

  double _rad(double deg) => deg * pi / 180;

  void _label(Canvas canvas, String text, Offset center) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: DefaultColors.muted,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 4;

    canvas.drawCircle(c, r, Paint()..color = Colors.white);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..color = DefaultColors.divider;
    canvas.drawCircle(c, r, ring..strokeWidth = 2);
    canvas.drawCircle(c, r * 0.7, ring..strokeWidth = 1);

    const cardinals = {'N': 0.0, 'E': 90.0, 'S': 180.0, 'O': 270.0};
    cardinals.forEach((label, deg) {
      final a = _rad(deg);
      _label(canvas, label, c + Offset(sin(a), -cos(a)) * (r - 12));
    });

    if (windDeg != null) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(_rad(windDeg!));
      final dash = Paint()
        ..color = DefaultColors.warning
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      for (double y = 0; y < r * 0.5; y += 8) {
        canvas.drawLine(Offset(0, -y), Offset(0, -(y + 4)), dash);
      }
      canvas.restore();
    }

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(_rad(turbineDeg));
    final arrow = Paint()
      ..color = DefaultColors.accent
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset.zero, Offset(0, -r * 0.55), arrow);
    final head = Path()
      ..moveTo(0, -r * 0.8)
      ..lineTo(-9, -r * 0.55)
      ..lineTo(9, -r * 0.55)
      ..close();
    canvas.drawPath(head, Paint()..color = DefaultColors.accent);
    canvas.restore();

    canvas.drawCircle(c, 6, Paint()..color = DefaultColors.accent);
    canvas.drawCircle(
      c,
      6,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.white
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_CompassPainter old) =>
      old.turbineDeg != turbineDeg || old.windDeg != windDeg;
}
```

### Comment fonctionne `_CompassPainter` ?
1. **Conversion degrés → radians** : En mathématiques informatiques (`dart:math`), `sin`, `cos` et `canvas.rotate` travaillent en radians ($\text{rad} = \text{deg} \times \frac{\pi}{180}$).
2. **`canvas.save()` / `translate` / `rotate` / `restore()`** : Pour dessiner la flèche tournée à n'importe quel angle sans calculs compliqués, on déplace l'origine au centre du cercle, on pivote la feuille, on dessine une simple flèche vers le haut, puis on restaure le repère !
3. **`shouldRepaint`** : Optimisation cruciale : Flutter ne redessine le canvas que si `turbineDeg` ou `windDeg` a réellement changé.

---

## 4. Attendu final

Pour valider cette étape (et clôturer le **Jour 5**) :
1. Vérifiez que les 9 fichiers métier sont bien créés dans `lib/features/ui/core/widgets/`.
2. Lancez l'analyse statique :
   ```bash
   flutter analyze
   ```
3. **Ce que vous devez observer :**
   - Zéro erreur sur l'ensemble du Design System.
   - Toute votre bibliothèque graphique est prête à être assemblée dans les pages du **Jour 6** !

Passons au **Jour 6** avec l'[Étape 22 : Les ViewModels MVVM](file:///d:/PROJECT2026/windenergy/tutoriel/jour%206/22_couche_presentation_viewmodels_mvvm.md).
