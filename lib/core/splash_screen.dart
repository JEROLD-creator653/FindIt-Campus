import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_controller.dart';
import '../core/config.dart';
import 'widgets/app_logo.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  static const _splashDuration = Duration(seconds: 4);

  late final AnimationController _mainController = AnimationController(
    vsync: this,
    duration: _splashDuration,
  )..forward();

  late final AnimationController _orbitController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3800),
  )..repeat();

  late final Animation<double> _fade = CurvedAnimation(
    parent: _mainController,
    curve: const Interval(0.0, 0.32, curve: Curves.easeOut),
  );

  late final Animation<double> _logoScale = Tween<double>(begin: 0.72, end: 1.0).animate(
    CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.1, 0.58, curve: Curves.elasticOut),
    ),
  );

  late final Animation<double> _logoTilt = Tween<double>(begin: -0.14, end: 0).animate(
    CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.12, 0.45, curve: Curves.easeOutBack),
    ),
  );

  late final Animation<double> _subtitleFade = CurvedAnimation(
    parent: _mainController,
    curve: const Interval(0.4, 0.78, curve: Curves.easeOut),
  );

  late final Animation<double> _progress = CurvedAnimation(
    parent: _mainController,
    curve: Curves.easeInOut,
  );

  bool _minTimeDone = false;
  bool _navigated = false;
  AuthStatus _latestStatus = AuthStatus.checking;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(authControllerProvider.notifier).initialize());
    Future.delayed(_splashDuration, () {
      if (!mounted) return;
      setState(() {
        _minTimeDone = true;
      });
      _tryNavigate();
    });
  }

  void _tryNavigate() {
    if (!mounted || _navigated || !_minTimeDone) return;

    if (_latestStatus == AuthStatus.authenticated) {
      _navigated = true;
      Navigator.pushReplacementNamed(context, Routes.home);
    } else if (_latestStatus == AuthStatus.unauthenticated) {
      _navigated = true;
      Navigator.pushReplacementNamed(context, Routes.login);
    }
  }

  @override
  void dispose() {
    _mainController.dispose();
    _orbitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    ref.listen(authControllerProvider, (previous, next) {
      _latestStatus = next.status;
      _tryNavigate();
    });

    return Scaffold(
      body: FadeTransition(
        opacity: _fade,
        child: AnimatedBuilder(
          animation: Listenable.merge([_mainController, _orbitController]),
          builder: (context, child) {
            final orbit = _orbitController.value * 6.28;
            final pulse = 0.92 + (0.08 * (0.5 + 0.5 * math.sin(1 + _mainController.value * 8)));

            return DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: const [
                    Color(0xFF031D33),
                    Color(0xFF0B3C5D),
                    Color(0xFF00A8A8),
                  ],
                  begin: Alignment(-1 + (_mainController.value * 0.6), -1),
                  end: Alignment(1, 1 - (_mainController.value * 0.5)),
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: -90 + (_mainController.value * 30),
                    top: 80,
                    child: _GlowBlob(
                      size: 190,
                      color: const Color(0xFFFFB347).withOpacity(0.28),
                    ),
                  ),
                  Positioned(
                    right: -70,
                    top: 180 - (_mainController.value * 35),
                    child: _GlowBlob(
                      size: 160,
                      color: Colors.white.withOpacity(0.1),
                    ),
                  ),
                  Positioned(
                    bottom: -100,
                    left: 40,
                    child: _GlowBlob(
                      size: 220,
                      color: const Color(0xFF00A8A8).withOpacity(0.3),
                    ),
                  ),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Transform.rotate(
                          angle: _logoTilt.value,
                          child: Transform.scale(
                            scale: _logoScale.value * pulse,
                            child: SizedBox(
                              width: 152,
                              height: 152,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Transform.rotate(
                                    angle: orbit,
                                    child: Container(
                                      width: 138,
                                      height: 138,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white.withOpacity(0.25),
                                          width: 1.4,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 126,
                                    height: 126,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white.withOpacity(0.08),
                                    ),
                                  ),
                                  const AppLogo(size: 96),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 26),
                        ShaderMask(
                          shaderCallback: (bounds) {
                            return const LinearGradient(
                              colors: [Color(0xFFFFFFFF), Color(0xFFFFD08A)],
                            ).createShader(bounds);
                          },
                          child: Text(
                            'FindIt Campus',
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: 0.6,
                                ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Opacity(
                          opacity: _subtitleFade.value,
                          child: Text(
                            'Find faster. Return smarter.',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: Colors.white.withOpacity(0.88),
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ),
                        const SizedBox(height: 30),
                        SizedBox(
                          width: 220,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: _progress.value,
                              minHeight: 8,
                              backgroundColor: Colors.white.withOpacity(0.18),
                              valueColor: const AlwaysStoppedAnimation(Color(0xFFFFB347)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _latestStatus == AuthStatus.checking
                              ? 'Loading your campus network...'
                              : 'Almost ready...',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onPrimary.withOpacity(0.76),
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _GlowBlob extends StatelessWidget {
  const _GlowBlob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(
            color: color,
            blurRadius: size * 0.45,
            spreadRadius: size * 0.07,
          ),
        ],
      ),
    );
  }
}
