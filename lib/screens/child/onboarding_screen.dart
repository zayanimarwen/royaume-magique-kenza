/// Premier lancement : Luna se présente, l'enfant choisit l'apparence de sa
/// princesse (peau, cheveux, robe — préréglages gratuits), puis découvre son
/// royaume. Le prénom (Kenza) se modifie plus tard dans l'espace parents.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_controller.dart';
import '../../app/providers.dart';
import '../../core/rewards/rewards.dart';
import '../../ui/art/luna.dart';
import '../../ui/art/princess.dart';
import '../../ui/art/scenery.dart';
import '../../ui/widgets/common.dart';
import 'widgets/child_kit.dart';
import '../../ui/design/nav_icon.dart';
import '../../ui/graphics/asset_registry.dart';
import '../../ui/graphics/graphic_image.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _emblem = 'icons/identite/logo_embleme';
  int _step = 0;
  static const _steps = 5; // intro, peau, cheveux, robe, royaume

  AppController get app => ref.read(appProvider);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _speakStep();
    });
  }

  String _stepText(AppController app) {
    final name = app.profile.childName;
    final comp = app.profile.companionName;
    return switch (_step) {
      0 => 'Bonjour $name ! Je suis $comp, la licorne du royaume. Je vais t’accompagner dans tes aventures.',
      1 => 'Choisis la couleur de peau de ta princesse.',
      2 => 'Choisis la couleur de ses cheveux.',
      3 => 'Choisis sa robe.',
      _ => 'Voici ton royaume, $name ! Il t’attend.',
    };
  }

  void _speakStep() => lunaSay(app, _stepText(app));

  void _next() {
    if (_step < _steps - 1) {
      setState(() => _step++);
      _speakStep();
    } else {
      _finish();
    }
  }

  void _back() {
    if (_step > 0) {
      setState(() => _step--);
      _speakStep();
    }
  }

  void _finish() {
    final a = app;
    a.updateProfile(a.profile.copyWith(onboarded: true));
    safeAudio(() => a.audio.sfx('magic_wand'));
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    final t = app.theme;
    return Scaffold(
      body: SceneryBackground.themed(
        kind: t.scene,
        animate: !app.parent.reduceMotion,
        illustration: 'games/bulles/bulles_fond',
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, c) {
              final wide = c.maxWidth >= 700 && c.maxWidth > c.maxHeight;
              final figureH = wide ? c.maxHeight * 0.62 : (c.maxHeight * 0.34).clamp(150.0, 320.0);
              final figures = Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Accueil : l'emblème du royaume à côté de Luna.
                  if (_step == 0 && AssetRegistry.instance.has(_emblem))
                    Flexible(
                      child: FittedBox(
                        child: GraphicImage(_emblem, size: figureH * 0.8, fallback: (_) => const SizedBox()),
                      ),
                    ),
                  if (_step > 0)
                    Flexible(
                      child: FittedBox(
                        child: PrincessAvatar(look: app.profile.avatarLook, size: figureH, waving: _step == _steps - 1),
                      ),
                    ),
                  Flexible(
                    child: FittedBox(
                      child: GestureDetector(
                        onTap: _speakStep,
                        child: SpeakingLuna(app: app, size: _step == 0 ? figureH : figureH * 0.6, mood: LunaMood.happy),
                      ),
                    ),
                  ),
                ],
              );
              final panel = Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SpeechBubble(text: _stepText(app), theme: t, fontSize: 20),
                  const SizedBox(height: 12),
                  _choices(app),
                ],
              );
              final nav = Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_step > 0) ...[
                    RoundIconButton(
                      key: const ValueKey('onb_back'),
                      icon: const NavIcon(Icons.arrow_back_rounded, color: Colors.white, size: 36),
                      onTap: _back,
                      color: t.secondary,
                      semanticLabel: 'Retour',
                    ),
                    const SizedBox(width: 20),
                  ],
                  RoundIconButton(
                    key: const ValueKey('onb_next'),
                    icon: NavIcon(
                      _step == _steps - 1 ? Icons.castle_rounded : Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 44,
                    ),
                    onTap: _next,
                    color: t.primary,
                    size: 84,
                    semanticLabel: _step == _steps - 1 ? 'Entrer dans le royaume' : 'Suivant',
                  ),
                ],
              );
              final parentLink = Align(
                alignment: Alignment.bottomRight,
                child: TextButton(
                  key: const ValueKey('onb_parent'),
                  onPressed: () => context.push('/parents'),
                  child: Text('Parent : configurer', style: kidText(13, t.ink.withValues(alpha: 0.75), bold: false)),
                ),
              );
              final dots = Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _steps; i++)
                    Container(
                      margin: const EdgeInsets.all(4),
                      width: i == _step ? 18 : 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: i <= _step ? t.primary : Colors.white,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                ],
              );
              if (wide) {
                return Column(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: Padding(padding: const EdgeInsets.all(16), child: figures),
                          ),
                          Expanded(
                            child: Center(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [panel, const SizedBox(height: 20), nav, dots],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    parentLink,
                  ],
                );
              }
              return Column(
                children: [
                  SizedBox(
                    height: figureH,
                    child: Padding(padding: const EdgeInsets.only(top: 8), child: figures),
                  ),
                  Expanded(
                    child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 8), child: panel),
                  ),
                  nav,
                  dots,
                  parentLink,
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _choices(AppController app) {
    final p = app.profile;
    Widget dot(String key, Color color, bool selected, VoidCallback onTap) => Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        key: ValueKey(key),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: selected ? app.theme.accent : Colors.transparent, width: 5),
          ),
          child: ColorDot(color: color, size: 64),
        ),
      ),
    );
    switch (_step) {
      case 1:
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (var i = 0; i < AvatarLook.skinPresets.length; i++)
              dot(
                'onb_skin_$i',
                AvatarLook.skinPresets[i],
                p.skinIndex == i,
                () => app.updateProfile(p.copyWith(skinIndex: i)),
              ),
          ],
        );
      case 2:
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (var i = 0; i < AvatarLook.hairPresets.length; i++)
              dot(
                'onb_hair_$i',
                AvatarLook.hairPresets[i],
                p.hairColorIndex == i,
                () => app.updateProfile(p.copyWith(hairColorIndex: i)),
              ),
          ],
        );
      case 3:
        final robes = shopItems.where((i) => i.category == ItemCategory.robe && i.cost == 0);
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (final r in robes)
              dot('onb_${r.id}', Color(int.parse(r.value, radix: 16)), p.robe == r.id, () {
                app.updateProfile(p.copyWith(robe: r.id));
                lunaSay(app, r.label);
              }),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
