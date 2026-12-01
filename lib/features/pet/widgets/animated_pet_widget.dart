import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../services/pet_engine_service.dart';

class AnimatedPetWidget extends StatefulWidget {
  final PetMood mood;
  final double size;
  final VoidCallback? onTap;
  final bool showAura;
  final String? equippedHat;
  final String? equippedGlasses;
  final String? equippedNeck;
  final String? equippedCharm;
  final String? equippedEffect;
  final bool isSleeping;
  final String? feedingTreat;
  final VoidCallback? onFeedingComplete;

  const AnimatedPetWidget({
    super.key,
    required this.mood,
    this.size = 220,
    this.onTap,
    this.showAura = true,
    this.equippedHat,
    this.equippedGlasses,
    this.equippedNeck,
    this.equippedCharm,
    this.equippedEffect,
    this.isSleeping = false,
    this.feedingTreat,
    this.onFeedingComplete,
  });

  @override
  State<AnimatedPetWidget> createState() => _AnimatedPetWidgetState();
}

class _AnimatedPetWidgetState extends State<AnimatedPetWidget>
    with TickerProviderStateMixin {
  late AnimationController _idleController;
  late AnimationController _flutterController;
  late AnimationController _blinkController;
  late AnimationController _tapBounceController;
  late AnimationController _feedingController;

  late Animation<double> _breatheAnim;
  late Animation<double> _wingAnim;
  late Animation<double> _earTwitchAnim;
  late Animation<double> _blinkAnim;
  late Animation<double> _bounceAnim;
  late Animation<double> _feedScaleAnim;
  late Animation<double> _feedYAnim;

  final List<_Particle> _tapParticles = [];

  @override
  void initState() {
    super.initState();

    // 1. Idle breathing
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    _breatheAnim = Tween<double>(begin: 0.96, end: 1.04).animate(
      CurvedAnimation(parent: _idleController, curve: Curves.easeInOutSine),
    );

    _earTwitchAnim = Tween<double>(begin: -0.05, end: 0.05).animate(
      CurvedAnimation(parent: _idleController, curve: Curves.easeInOutQuad),
    );

    // 2. Wing flutter
    _flutterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _wingAnim = Tween<double>(begin: -0.2, end: 0.25).animate(
      CurvedAnimation(parent: _flutterController, curve: Curves.easeInOutSine),
    );

    // 3. Eye blinking
    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat();

    _blinkAnim = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween<double>(1.0), weight: 92),
      TweenSequenceItem(tween: Tween<double>(begin: 1.0, end: 0.05), weight: 4),
      TweenSequenceItem(tween: Tween<double>(begin: 0.05, end: 1.0), weight: 4),
    ]).animate(_blinkController);

    // 4. Tap reaction bounce
    _tapBounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    _bounceAnim =
        TweenSequence<double>([
          TweenSequenceItem(
            tween: Tween<double>(begin: 1.0, end: 1.15),
            weight: 40,
          ),
          TweenSequenceItem(
            tween: Tween<double>(begin: 1.15, end: 0.95),
            weight: 30,
          ),
          TweenSequenceItem(
            tween: Tween<double>(begin: 0.95, end: 1.0),
            weight: 30,
          ),
        ]).animate(
          CurvedAnimation(parent: _tapBounceController, curve: Curves.easeOut),
        );

    // 5. Feeding animation
    _feedingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _feedYAnim = Tween<double>(begin: -60, end: 15).animate(
      CurvedAnimation(parent: _feedingController, curve: Curves.bounceOut),
    );

    _feedScaleAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 0.0, end: 1.4), weight: 40),
      TweenSequenceItem(tween: Tween<double>(begin: 1.4, end: 1.0), weight: 30),
      TweenSequenceItem(tween: Tween<double>(begin: 1.0, end: 0.0), weight: 30),
    ]).animate(_feedingController);

    _feedingController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onFeedingComplete?.call();
      }
    });

    if (widget.feedingTreat != null) {
      _feedingController.forward(from: 0.0);
    }
  }

  @override
  void didUpdateWidget(covariant AnimatedPetWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.feedingTreat != null &&
        widget.feedingTreat != oldWidget.feedingTreat) {
      _feedingController.forward(from: 0.0);
    }
  }

  void _handleTap() {
    _tapBounceController.forward(from: 0.0);

    final random = math.Random();
    for (int i = 0; i < 4; i++) {
      _tapParticles.add(
        _Particle(
          x: (random.nextDouble() - 0.5) * widget.size * 0.7,
          y: (random.nextDouble() - 0.5) * widget.size * 0.7,
          icon: random.nextBool() ? '💖' : '✨',
        ),
      );
    }

    if (_tapParticles.length > 12) {
      _tapParticles.removeRange(0, _tapParticles.length - 12);
    }

    widget.onTap?.call();
    setState(() {});
  }

  @override
  void dispose() {
    _idleController.dispose();
    _flutterController.dispose();
    _blinkController.dispose();
    _tapBounceController.dispose();
    _feedingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: RepaintBoundary(
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: AnimatedBuilder(
            animation: Listenable.merge([
              _idleController,
              _flutterController,
              _blinkController,
              _tapBounceController,
              _feedingController,
            ]),
            builder: (context, _) {
              final scale =
                  (widget.isSleeping ? 0.98 : _breatheAnim.value) *
                  (_bounceAnim.value);

              return Stack(
                alignment: Alignment.center,
                children: [
                  // 1. Ambient Mood/Effect Aura
                  if (widget.showAura)
                    CustomPaint(
                      size: Size.square(widget.size),
                      painter: _MoonArc(_breatheAnim.value),
                    ),

                  // 2. Custom Painted Fantasy Furling Body & Expressions & Wardrobe
                  Transform.scale(
                    scale: scale,
                    child: CustomPaint(
                      size: Size(widget.size, widget.size),
                      painter: _LumiPainter(
                        mood: widget.mood,
                        wingRotation: _wingAnim.value,
                        earTwitch: _earTwitchAnim.value,
                        blinkProgress: widget.isSleeping
                            ? 0.0
                            : _blinkAnim.value,
                        equippedHat: widget.equippedHat,
                        equippedGlasses: widget.equippedGlasses,
                        equippedNeck: widget.equippedNeck,
                        equippedCharm: widget.equippedCharm,
                        equippedEffect: widget.equippedEffect,
                        isSleeping: widget.isSleeping,
                      ),
                    ),
                  ),

                  // 3. Feeding Treat Animation
                  if (_feedingController.isAnimating &&
                      widget.feedingTreat != null)
                    Transform.translate(
                      offset: Offset(0, _feedYAnim.value),
                      child: Transform.scale(
                        scale: _feedScaleAnim.value,
                        child: Text(
                          widget.feedingTreat!,
                          style: const TextStyle(fontSize: 36),
                        ),
                      ),
                    ),

                  // 4. Floating Tap Particles
                  ..._tapParticles.map(
                    (p) => _AnimatedParticleWidget(particle: p),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _MoonArc extends CustomPainter {
  const _MoonArc(this.breath);
  final double breath;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide * .44;
    final ring = Paint()
      ..color = const Color(0x9CB9E5FF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi * .86,
      math.pi * 1.45,
      false,
      ring,
    );
    final phase = -math.pi / 2 + (breath - 1) * 8;
    canvas.drawCircle(
      center + Offset.fromDirection(phase, radius),
      2.3,
      Paint()..color = const Color(0xFFB9E5FF),
    );
  }

  @override
  bool shouldRepaint(_MoonArc oldDelegate) => oldDelegate.breath != breath;
}

class _LumiPainter extends CustomPainter {
  final PetMood mood;
  final double wingRotation;
  final double earTwitch;
  final double blinkProgress;
  final String? equippedHat;
  final String? equippedGlasses;
  final String? equippedNeck;
  final String? equippedCharm;
  final String? equippedEffect;
  final bool isSleeping;

  _LumiPainter({
    required this.mood,
    required this.wingRotation,
    required this.earTwitch,
    required this.blinkProgress,
    this.equippedHat,
    this.equippedGlasses,
    this.equippedNeck,
    this.equippedCharm,
    this.equippedEffect,
    this.isSleeping = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + 10);
    final radius = size.width * 0.32;

    _drawEffectsBackground(canvas, center, radius);
    _drawWings(canvas, center, radius);
    _drawEars(canvas, center, radius);
    _drawBody(canvas, center, radius);
    _drawNeckwear(canvas, center, radius);
    _drawCrystalAntennae(canvas, center, radius);
    _drawRunes(canvas, center, radius);
    _drawEyes(canvas, center, radius);
    _drawGlasses(canvas, center, radius);
    _drawFaceFeatures(canvas, center, radius);
    _drawCharm(canvas, center, radius);

    if (equippedHat != null && equippedHat != 'None') {
      _drawHat(canvas, center, radius);
    }

    _drawEffectsForeground(canvas, center, radius);
  }

  void _drawEffectsBackground(Canvas canvas, Offset center, double radius) {
    final eff = equippedEffect?.toLowerCase() ?? '';
    if (eff.contains('rainbow')) {
      final rainbowPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..shader = const SweepGradient(
          colors: [
            Color(0xFFFF8A80),
            Color(0xFFFFD180),
            Color(0xFFFFFF8D),
            Color(0xFFB9F6CA),
            Color(0xFF80D8FF),
            Color(0xFFEA80FC),
            Color(0xFFFF8A80),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius * 1.3));
      canvas.drawCircle(center, radius * 1.35, rainbowPaint);
    } else if (eff.contains('rune')) {
      final runeOrbitPaint = Paint()
        ..color = const Color(0x66BA68C8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawCircle(center, radius * 1.25, runeOrbitPaint);
    }
  }

  void _drawWings(Canvas canvas, Offset center, double radius) {
    final wingPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFBFD1DF), Color(0xFF9AB6CF), Color(0xFF293B52)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromCircle(center: center, radius: radius * 1.5));

    // Left Wing
    canvas.save();
    canvas.translate(center.dx - radius * 0.75, center.dy);
    canvas.rotate(-0.35 + wingRotation);
    final leftWingPath = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(
        -radius * 0.6,
        -radius * 0.4,
        -radius * 0.8,
        radius * 0.1,
      )
      ..quadraticBezierTo(-radius * 0.5, radius * 0.4, 0, radius * 0.3)
      ..close();
    canvas.drawPath(leftWingPath, wingPaint);
    canvas.restore();

    // Right Wing
    canvas.save();
    canvas.translate(center.dx + radius * 0.75, center.dy);
    canvas.rotate(0.35 - wingRotation);
    final rightWingPath = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(
        radius * 0.6,
        -radius * 0.4,
        radius * 0.8,
        radius * 0.1,
      )
      ..quadraticBezierTo(radius * 0.5, radius * 0.4, 0, radius * 0.3)
      ..close();
    canvas.drawPath(rightWingPath, wingPaint);
    canvas.restore();
  }

  void _drawEars(Canvas canvas, Offset center, double radius) {
    final earOuterPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFF9AB6CF), Color(0xFF293B52)],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 1.6));

    final earInnerPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFB5CDDF), Color(0xFF547694)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    final isDrooping =
        mood == PetMood.tired || mood == PetMood.sleepy || isSleeping;
    final earAngleOffset = isDrooping ? 0.35 : 0.0;

    // Left Ear
    canvas.save();
    canvas.translate(center.dx - radius * 0.65, center.dy - radius * 0.65);
    canvas.rotate(-0.45 + earTwitch + earAngleOffset);
    final leftEarPath = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(
        -radius * 0.5,
        -radius * 0.7,
        -radius * 0.15,
        -radius * 0.9,
      )
      ..quadraticBezierTo(radius * 0.35, -radius * 0.5, 0, 0)
      ..close();
    canvas.drawPath(leftEarPath, earOuterPaint);

    final leftInnerPath = Path()
      ..moveTo(-radius * 0.05, -radius * 0.1)
      ..quadraticBezierTo(
        -radius * 0.35,
        -radius * 0.6,
        -radius * 0.15,
        -radius * 0.75,
      )
      ..quadraticBezierTo(
        radius * 0.2,
        -radius * 0.45,
        -radius * 0.05,
        -radius * 0.1,
      )
      ..close();
    canvas.drawPath(leftInnerPath, earInnerPaint);
    canvas.restore();

    // Right Ear
    canvas.save();
    canvas.translate(center.dx + radius * 0.65, center.dy - radius * 0.65);
    canvas.rotate(0.45 - earTwitch - earAngleOffset);
    final rightEarPath = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(
        radius * 0.5,
        -radius * 0.7,
        radius * 0.15,
        -radius * 0.9,
      )
      ..quadraticBezierTo(-radius * 0.35, -radius * 0.5, 0, 0)
      ..close();
    canvas.drawPath(rightEarPath, earOuterPaint);

    final rightInnerPath = Path()
      ..moveTo(radius * 0.05, -radius * 0.1)
      ..quadraticBezierTo(
        radius * 0.35,
        -radius * 0.6,
        radius * 0.15,
        -radius * 0.75,
      )
      ..quadraticBezierTo(
        -radius * 0.2,
        -radius * 0.45,
        radius * 0.05,
        -radius * 0.1,
      )
      ..close();
    canvas.drawPath(rightInnerPath, earInnerPaint);
    canvas.restore();
  }

  void _drawBody(Canvas canvas, Offset center, double radius) {
    final bodyPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.2, -0.3),
        colors: [
          Color(0xFFE5EDF4),
          Color(0xFFBFD1DF),
          Color(0xFF9AB6CF),
          Color(0xFF293B52),
        ],
        stops: [0.0, 0.4, 0.75, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 1.1));

    canvas.drawCircle(center, radius, bodyPaint);

    // Fluffy tummy belly patch
    final bellyPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFFFFF), Color(0xFFE6EDF2)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    final bellyRect = Rect.fromCenter(
      center: Offset(center.dx, center.dy + radius * 0.35),
      width: radius * 1.1,
      height: radius * 0.75,
    );
    canvas.drawOval(bellyRect, bellyPaint);
  }

  void _drawNeckwear(Canvas canvas, Offset center, double radius) {
    if (equippedNeck == null || equippedNeck == 'None') return;
    final neck = equippedNeck!.toLowerCase();
    final neckY = center.dy + radius * 0.68;

    if (neck.contains('bow')) {
      final bowPaint = Paint()..color = const Color(0xFFFF4081);
      canvas.drawCircle(Offset(center.dx, neckY), 6, bowPaint);
      final leftWing = Path()
        ..moveTo(center.dx, neckY)
        ..lineTo(center.dx - 14, neckY - 8)
        ..lineTo(center.dx - 14, neckY + 8)
        ..close();
      final rightWing = Path()
        ..moveTo(center.dx, neckY)
        ..lineTo(center.dx + 14, neckY - 8)
        ..lineTo(center.dx + 14, neckY + 8)
        ..close();
      canvas.drawPath(leftWing, bowPaint);
      canvas.drawPath(rightWing, bowPaint);
    } else if (neck.contains('scarf')) {
      final scarfPaint = Paint()
        ..color = const Color(0xFFE53935)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(center.dx, neckY - 4),
          width: radius * 0.9,
          height: radius * 0.35,
        ),
        0.1,
        math.pi * 0.8,
        false,
        scarfPaint,
      );
    } else if (neck.contains('choker')) {
      final chokerPaint = Paint()
        ..color = const Color(0xFFFFB300)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4;
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(center.dx, neckY - 6),
          width: radius * 0.85,
          height: radius * 0.3,
        ),
        0.1,
        math.pi * 0.8,
        false,
        chokerPaint,
      );
    } else if (neck.contains('cape')) {
      final capePaint = Paint()..color = const Color(0xFF4A148C);
      final capePath = Path()
        ..moveTo(center.dx - radius * 0.6, neckY)
        ..quadraticBezierTo(
          center.dx,
          neckY + 22,
          center.dx + radius * 0.6,
          neckY,
        )
        ..lineTo(center.dx + radius * 0.7, neckY + 26)
        ..lineTo(center.dx - radius * 0.7, neckY + 26)
        ..close();
      canvas.drawPath(capePath, capePaint);
    }
  }

  void _drawCrystalAntennae(Canvas canvas, Offset center, double radius) {
    final antennaY = center.dy - radius * 0.88;

    final crystalPaint = Paint()
      ..shader =
          const LinearGradient(
            colors: [Color(0xFF80D8FF), Color(0xFF0091EA)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ).createShader(
            Rect.fromCircle(center: Offset(center.dx, antennaY), radius: 14),
          );

    // Left crystal antenna
    final leftPath = Path()
      ..moveTo(center.dx - radius * 0.22, antennaY + 12)
      ..lineTo(center.dx - radius * 0.28, antennaY - 4)
      ..lineTo(center.dx - radius * 0.22, antennaY - 14)
      ..lineTo(center.dx - radius * 0.16, antennaY - 4)
      ..close();
    canvas.drawPath(leftPath, crystalPaint);

    // Right crystal antenna
    final rightPath = Path()
      ..moveTo(center.dx + radius * 0.22, antennaY + 12)
      ..lineTo(center.dx + radius * 0.28, antennaY - 4)
      ..lineTo(center.dx + radius * 0.22, antennaY - 14)
      ..lineTo(center.dx + radius * 0.16, antennaY - 4)
      ..close();
    canvas.drawPath(rightPath, crystalPaint);
  }

  void _drawRunes(Canvas canvas, Offset center, double radius) {
    final runeY = center.dy - radius * 0.58;
    final runeColor = (mood == PetMood.sleepy || isSleeping)
        ? const Color(0x66587999)
        : const Color(0xFF638CAA);

    final runePaint = Paint()
      ..color = runeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;

    final runeCenter = Offset(center.dx, runeY);
    final runePath = Path()
      ..moveTo(runeCenter.dx, runeCenter.dy - 8)
      ..lineTo(runeCenter.dx + 6, runeCenter.dy)
      ..lineTo(runeCenter.dx, runeCenter.dy + 8)
      ..lineTo(runeCenter.dx - 6, runeCenter.dy)
      ..close();
    canvas.drawPath(runePath, runePaint);
    canvas.drawCircle(runeCenter, 2.0, Paint()..color = runeColor);
  }

  void _drawEyes(Canvas canvas, Offset center, double radius) {
    final eyeY = center.dy - radius * 0.12;
    final eyeSpacing = radius * 0.42;

    if (mood == PetMood.resting || mood == PetMood.sleepy || isSleeping) {
      final closedEyePaint = Paint()
        ..color = const Color(0xFF293B52)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round;

      // Left eye curve
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(center.dx - eyeSpacing, eyeY),
          width: 22,
          height: 16,
        ),
        0.2,
        math.pi * 0.8,
        false,
        closedEyePaint,
      );

      // Right eye curve
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(center.dx + eyeSpacing, eyeY),
          width: 22,
          height: 16,
        ),
        0.2,
        math.pi * 0.8,
        false,
        closedEyePaint,
      );

      // Floating Zzz
      final zPaint = TextPainter(
        text: const TextSpan(
          text: 'Zzz',
          style: TextStyle(
            color: Color(0xFF293B52),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      zPaint.paint(
        canvas,
        Offset(center.dx + radius * 0.55, center.dy - radius * 0.85),
      );
      return;
    }

    final eyeRadius = radius * 0.24;
    final eyeHeight = eyeRadius * blinkProgress;

    final eyePaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(0.1, 0.1),
        colors: [Color(0xFF314963), Color(0xFF16283C)],
      ).createShader(Rect.fromCircle(center: center, radius: eyeRadius));

    // Left Eye
    final leftEyeCenter = Offset(center.dx - eyeSpacing, eyeY);
    canvas.drawOval(
      Rect.fromCenter(
        center: leftEyeCenter,
        width: eyeRadius * 1.7,
        height: eyeHeight * 2.0,
      ),
      eyePaint,
    );

    // Right Eye
    final rightEyeCenter = Offset(center.dx + eyeSpacing, eyeY);
    canvas.drawOval(
      Rect.fromCenter(
        center: rightEyeCenter,
        width: eyeRadius * 1.7,
        height: eyeHeight * 2.0,
      ),
      eyePaint,
    );

    if (blinkProgress > 0.5) {
      final starPaint = Paint()..color = Colors.white;
      canvas.drawCircle(
        Offset(leftEyeCenter.dx - 4, leftEyeCenter.dy - 5),
        4.5,
        starPaint,
      );
      canvas.drawCircle(
        Offset(leftEyeCenter.dx + 4, leftEyeCenter.dy + 4),
        2.0,
        starPaint,
      );

      canvas.drawCircle(
        Offset(rightEyeCenter.dx - 4, rightEyeCenter.dy - 5),
        4.5,
        starPaint,
      );
      canvas.drawCircle(
        Offset(rightEyeCenter.dx + 4, rightEyeCenter.dy + 4),
        2.0,
        starPaint,
      );
    }

    // Rosy cheeks
    final cheekPaint = Paint()
      ..color = const Color(0x4DFF80AB)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(
      Offset(center.dx - eyeSpacing * 1.25, eyeY + 16),
      11,
      cheekPaint,
    );
    canvas.drawCircle(
      Offset(center.dx + eyeSpacing * 1.25, eyeY + 16),
      11,
      cheekPaint,
    );
  }

  void _drawGlasses(Canvas canvas, Offset center, double radius) {
    if (equippedGlasses == null || equippedGlasses == 'None') return;
    final g = equippedGlasses!.toLowerCase();
    final eyeY = center.dy - radius * 0.12;
    final eyeSpacing = radius * 0.42;

    if (g.contains('shades')) {
      final framePaint = Paint()
        ..color = const Color(0xFF212121)
        ..style = PaintingStyle.fill;
      final lensPaint = Paint()
        ..color = const Color(0xDD000000)
        ..style = PaintingStyle.fill;

      // Left lens
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(center.dx - eyeSpacing, eyeY),
            width: 34,
            height: 22,
          ),
          const Radius.circular(8),
        ),
        lensPaint,
      );
      // Right lens
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(center.dx + eyeSpacing, eyeY),
            width: 34,
            height: 22,
          ),
          const Radius.circular(8),
        ),
        lensPaint,
      );
      // Bridge
      canvas.drawLine(
        Offset(center.dx - eyeSpacing + 17, eyeY - 2),
        Offset(center.dx + eyeSpacing - 17, eyeY - 2),
        framePaint..strokeWidth = 3,
      );
    } else if (g.contains('spectacles')) {
      final goldPaint = Paint()
        ..color = const Color(0xFFFFD54F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5;

      canvas.drawCircle(Offset(center.dx - eyeSpacing, eyeY), 15, goldPaint);
      canvas.drawCircle(Offset(center.dx + eyeSpacing, eyeY), 15, goldPaint);
      canvas.drawLine(
        Offset(center.dx - eyeSpacing + 15, eyeY),
        Offset(center.dx + eyeSpacing - 15, eyeY),
        goldPaint,
      );
    } else if (g.contains('monocle')) {
      final goldPaint = Paint()
        ..color = const Color(0xFFFFD54F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      canvas.drawCircle(Offset(center.dx + eyeSpacing, eyeY), 16, goldPaint);
      canvas.drawLine(
        Offset(center.dx + eyeSpacing + 16, eyeY),
        Offset(center.dx + eyeSpacing + 22, eyeY + 28),
        goldPaint..strokeWidth = 1.5,
      );
    } else if (g.contains('goggles')) {
      final brassPaint = Paint()
        ..color = const Color(0xFF8D6E63)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4;
      canvas.drawCircle(Offset(center.dx - eyeSpacing, eyeY), 16, brassPaint);
      canvas.drawCircle(Offset(center.dx + eyeSpacing, eyeY), 16, brassPaint);
    }
  }

  void _drawFaceFeatures(Canvas canvas, Offset center, double radius) {
    final mouthY = center.dy + radius * 0.16;

    final nosePaint = Paint()..color = const Color(0xFF304258);
    final nosePath = Path()
      ..moveTo(center.dx, mouthY - 6)
      ..lineTo(center.dx - 3.5, mouthY - 1)
      ..lineTo(center.dx + 3.5, mouthY - 1)
      ..close();
    canvas.drawPath(nosePath, nosePaint);

    final mouthPaint = Paint()
      ..color = const Color(0xFF293B52)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    if (mood == PetMood.happy) {
      final smilePath = Path()
        ..moveTo(center.dx - 9, mouthY + 4)
        ..quadraticBezierTo(center.dx, mouthY + 13, center.dx + 9, mouthY + 4);
      canvas.drawPath(smilePath, mouthPaint);
    } else if (mood == PetMood.tired || mood == PetMood.sleepy || isSleeping) {
      final droopPath = Path()
        ..moveTo(center.dx - 6, mouthY + 8)
        ..quadraticBezierTo(center.dx, mouthY + 4, center.dx + 6, mouthY + 8);
      canvas.drawPath(droopPath, mouthPaint);
    } else {
      final gentlePath = Path()
        ..moveTo(center.dx - 6, mouthY + 5)
        ..quadraticBezierTo(center.dx, mouthY + 9, center.dx + 6, mouthY + 5);
      canvas.drawPath(gentlePath, mouthPaint);
    }
  }

  void _drawCharm(Canvas canvas, Offset center, double radius) {
    final ribbonY = center.dy + radius * 0.72;
    final ribbonPaint = Paint()
      ..color = const Color(0xFF587999)
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke;

    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(center.dx, ribbonY - 8),
        width: radius * 0.8,
        height: radius * 0.3,
      ),
      0.1,
      math.pi * 0.8,
      false,
      ribbonPaint,
    );

    final charm = equippedCharm?.toLowerCase() ?? '';
    List<Color> gradientColors;
    if (charm.contains('star')) {
      gradientColors = const [Color(0xFF80D8FF), Color(0xFF0091EA)];
    } else if (charm.contains('rune')) {
      gradientColors = const [Color(0xFFEA80FC), Color(0xFFAA00FF)];
    } else if (charm.contains('amethyst') || charm.contains('crystal')) {
      gradientColors = const [Color(0xFF9AB6CF), Color(0xFF7B1FA2)];
    } else if (charm.contains('heart') || charm.contains('vitality')) {
      gradientColors = const [Color(0xFFFF80AB), Color(0xFFD50000)];
    } else {
      gradientColors = const [Color(0xFFFFD54F), Color(0xFFFF8F00)];
    }

    final charmPaint = Paint()
      ..shader = RadialGradient(colors: gradientColors).createShader(
        Rect.fromCircle(center: Offset(center.dx, ribbonY + 2), radius: 8),
      );

    canvas.drawCircle(Offset(center.dx, ribbonY + 2), 7.0, charmPaint);
  }

  void _drawHat(Canvas canvas, Offset center, double radius) {
    final hatY = center.dy - radius * 0.95;
    final textPainter = TextPainter(
      text: TextSpan(
        text: equippedHat?.split(' ').first ?? '👑',
        style: const TextStyle(fontSize: 32),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, Offset(center.dx - 16, hatY - 20));
  }

  void _drawEffectsForeground(Canvas canvas, Offset center, double radius) {
    final eff = equippedEffect?.toLowerCase() ?? '';
    if (eff.contains('sparkle')) {
      final starPaint = Paint()..color = const Color(0xCCFFD54F);
      canvas.drawCircle(
        Offset(center.dx - radius * 0.8, center.dy - radius * 0.5),
        3,
        starPaint,
      );
      canvas.drawCircle(
        Offset(center.dx + radius * 0.85, center.dy + radius * 0.3),
        3.5,
        starPaint,
      );
      canvas.drawCircle(
        Offset(center.dx - radius * 0.6, center.dy + radius * 0.7),
        2.5,
        starPaint,
      );
    } else if (eff.contains('confetti')) {
      canvas.drawRect(
        Rect.fromLTWH(center.dx - radius * 0.7, center.dy - radius * 0.8, 5, 5),
        Paint()..color = Colors.amber,
      );
      canvas.drawRect(
        Rect.fromLTWH(center.dx + radius * 0.6, center.dy - radius * 0.6, 5, 5),
        Paint()..color = Colors.pinkAccent,
      );
      canvas.drawRect(
        Rect.fromLTWH(
          center.dx + radius * 0.75,
          center.dy + radius * 0.4,
          5,
          5,
        ),
        Paint()..color = Colors.cyanAccent,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LumiPainter oldDelegate) {
    return oldDelegate.mood != mood ||
        oldDelegate.wingRotation != wingRotation ||
        oldDelegate.earTwitch != earTwitch ||
        oldDelegate.blinkProgress != blinkProgress ||
        oldDelegate.equippedHat != equippedHat ||
        oldDelegate.equippedGlasses != equippedGlasses ||
        oldDelegate.equippedNeck != equippedNeck ||
        oldDelegate.equippedCharm != equippedCharm ||
        oldDelegate.equippedEffect != equippedEffect ||
        oldDelegate.isSleeping != isSleeping;
  }
}

class _Particle {
  final double x;
  final double y;
  final String icon;

  _Particle({required this.x, required this.y, required this.icon});
}

class _AnimatedParticleWidget extends StatefulWidget {
  final _Particle particle;

  const _AnimatedParticleWidget({required this.particle});

  @override
  State<_AnimatedParticleWidget> createState() =>
      _AnimatedParticleWidgetState();
}

class _AnimatedParticleWidgetState extends State<_AnimatedParticleWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<double> _transY;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();

    _fade = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));

    _transY = Tween<double>(
      begin: 0,
      end: -45,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutQuad));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        return Transform.translate(
          offset: Offset(widget.particle.x, widget.particle.y + _transY.value),
          child: Opacity(
            opacity: _fade.value,
            child: Text(
              widget.particle.icon,
              style: const TextStyle(fontSize: 22),
            ),
          ),
        );
      },
    );
  }
}
