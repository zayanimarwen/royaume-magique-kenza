/// Le livre de l'aventure : chaque scène déjà vécue devient un chapitre que
/// Kenza peut rejouer avec les voix (arrivée dans un monde, clé de cristal,
/// objet magique, réveil de Zakaria…). Aucune image en plus : les vignettes
/// sont les lieux de la carte, les chapitres sont les scènes elles-mêmes.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_controller.dart';
import '../../app/providers.dart';
import '../../core/story/story.dart';
import '../../ui/art/props.dart';
import '../../ui/art/scenery.dart';
import '../../ui/design/fairy.dart';
import '../../ui/graphics/asset_registry.dart';
import '../../ui/graphics/graphic_image.dart';
import '../../ui/graphics/zakaria/zakaria_tower.dart';
import 'map/map_data.dart';
import 'widgets/child_kit.dart';
import '../../ui/design/nav_icon.dart';

class BookChapter {
  const BookChapter({
    required this.id,
    required this.title,
    required this.route,
    required this.place,
    required this.badge,
    this.subtitle,
    this.towerStage,
    this.illustration,
  });

  /// Identifiant stable (clé des tests) : `S00`, `S11_jardin`…
  final String id;
  final String title;
  final String? subtitle;
  final String route;

  /// Lieu de la carte dont l'illustration sert de vignette.
  final String place;
  final PropKind badge;

  /// Étape de la tour montrée en vignette (chapitres de la tour).
  final TowerStage? towerStage;

  /// Illustration de la scène elle-même (lot 09), prioritaire sur le lieu.
  final String? illustration;
}

String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// Chapitres déjà vécus, dans l'ordre de l'histoire : l'ouverture, puis
/// chaque monde (arrivée, clé, objet magique), puis la tour de Zakaria.
List<BookChapter> bookChapters(StoryState story) {
  final seen = story.scenes;
  final out = <BookChapter>[
    if (seen.contains('S00'))
      const BookChapter(
        id: 'S00',
        title: 'Le sort du royaume',
        route: '/scene/S00',
        place: 'chateau_kenza',
        badge: PropKind.moon,
      ),
  ];
  for (var i = 0; i < storyWorlds.length; i++) {
    final w = storyWorlds[i];
    final place = mapPlaces.where((p) => p.world == w.id).firstOrNull?.id ?? 'chateau_kenza';
    final arrival = 'S${(i + 1).toString().padLeft(2, '0')}';
    if (seen.contains(arrival)) {
      out.add(
        BookChapter(
          id: arrival,
          title: w.name,
          subtitle: 'L’arrivée',
          route: '/scene/$arrival',
          place: place,
          badge: PropKind.mapPin,
        ),
      );
    }
    // Clé gagnée en jouant (une clé offerte par le parent n'a pas de scène).
    if (story.hasKey(w.id) && !story.gifted.contains(w.id)) {
      out.add(
        BookChapter(
          id: 'S11_${w.id}',
          title: 'La clé de cristal',
          subtitle: w.name,
          route: '/scene/S11?monde=${w.id}',
          place: place,
          badge: PropKind.key,
        ),
      );
    }
    if (story.magic.contains(w.id)) {
      out.add(
        BookChapter(
          id: 'S15_${w.id}',
          title: _cap(w.magicObject),
          subtitle: 'Un cadeau de ${w.guardian}',
          route: '/scene/S15?monde=${w.id}',
          place: place,
          badge: PropKind.wand,
        ),
      );
    }
  }
  const tower = [
    ('S12', 'La bulle s’éclaircit', TowerStage.t1),
    ('S13', 'Zakaria parle en rêvant', TowerStage.t2),
    ('S14', 'Zakaria ouvre un œil', TowerStage.t3),
    ('S16', 'Le réveil de Zakaria', TowerStage.awake),
  ];
  for (final (id, title, stage) in tower) {
    if (seen.contains(id)) {
      out.add(
        BookChapter(
          id: id,
          title: title,
          subtitle: 'La tour de Zakaria',
          route: '/scene/$id',
          place: 'tour_zakaria',
          badge: id == 'S16' ? PropKind.crown : PropKind.bubble,
          towerStage: stage,
          illustration: id == 'S16' ? 'story/retrouvailles_illustration' : null,
        ),
      );
    }
  }
  if (seen.contains('S17')) {
    out.add(
      const BookChapter(
        id: 'S17',
        title: 'Zakaria rejoint l’aventure',
        subtitle: 'Tous les trois',
        route: '/scene/S17',
        place: 'chateau_kenza',
        badge: PropKind.heart,
        illustration: 'worlds/fete/fete_scene_bg',
      ),
    );
  }
  return out;
}

class BookScreen extends ConsumerWidget {
  const BookScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    final t = app.theme;
    final chapters = bookChapters(app.rewards.story);
    return Scaffold(
      body: SceneryBackground.themed(
        kind: t.scene,
        animate: !app.parent.reduceMotion,
        illustration: 'games/mot_disparu/mot_disparu_fond',
        child: SafeArea(
          child: Column(
            children: [
              ChildTopBar(app: app, title: 'Le livre de l’aventure'),
              Expanded(
                child: chapters.isEmpty
                    ? _Empty(app: app)
                    : LayoutBuilder(
                        builder: (context, box) {
                          final cols = (box.maxWidth / 190).floor().clamp(2, 6);
                          final w = (box.maxWidth - 24 - (cols - 1) * 12) / cols;
                          return SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(12, 6, 12, 24),
                            child: Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: [
                                // La couverture ouvre le livre (même largeur qu'une carte).
                                if (AssetRegistry.instance.has(BookCover.image)) BookCover(width: w),
                                for (final c in chapters)
                                  _ChapterCard(app: app, chapter: c, width: w, onTap: () => context.push(c.route)),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Couverture illustrée du livre (lot 09) ; le titre est écrit par
/// l'application, dans le bandeau violet au-dessus du médaillon.
class BookCover extends StatelessWidget {
  const BookCover({super.key, required this.width});
  final double width;

  static const image = 'story/livre_aventure_couverture';

  @override
  Widget build(BuildContext context) {
    final h = width * 4 / 3;
    return SizedBox(
      key: const ValueKey('book_cover'),
      width: width,
      height: h,
      child: DecoratedBox(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), boxShadow: Fairy.softShadow(depth: 6)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            fit: StackFit.expand,
            children: [
              GraphicImage(
                image,
                fit: BoxFit.fill,
                fallback: (_) => const ColoredBox(color: Color(0xFFB49AEB)),
              ),
              // Bandeau libre de l'illustration : entre l'ornement du haut (10 %)
              // et le haut du médaillon (27 %), à droite de la reliure (12 %).
              Positioned(
                left: width * 0.14,
                right: width * 0.06,
                top: h * 0.105,
                height: h * 0.16,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Le livre\nde l’aventure',
                    textAlign: TextAlign.center,
                    style: kidText(30, const Color(0xFFFFF5E3)).copyWith(
                      height: 1.05,
                      shadows: const [
                        Shadow(color: Color(0xFF39245D), blurRadius: 0, offset: Offset(0, 2)),
                        Shadow(color: Color(0xAA39245D), blurRadius: 6),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.app});
  final AppController app;

  static const text = 'Ton livre se remplira au fil de l’aventure. Chaque histoire vécue y sera rangée.';

  @override
  Widget build(BuildContext context) => Center(
    child: GestureDetector(
      key: const ValueKey('book_empty'),
      onTap: () => lunaSay(app, text),
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(20),
        constraints: const BoxConstraints(maxWidth: 460),
        decoration: BoxDecoration(
          color: const Color(0xF2FFF5E3),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: Fairy.or, width: 3),
          boxShadow: Fairy.softShadow(depth: 4),
        ),
        child: Row(
          children: [
            const Prop(kind: PropKind.book, size: 64),
            const SizedBox(width: 14),
            Expanded(child: Text(text, style: kidText(18, app.theme.ink))),
          ],
        ),
      ),
    ),
  );
}

class _ChapterCard extends StatelessWidget {
  const _ChapterCard({required this.app, required this.chapter, required this.width, required this.onTap});
  final AppController app;
  final BookChapter chapter;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = app.theme;
    final place = mapPlaces.where((p) => p.id == chapter.place).firstOrNull;
    final pic = width * 0.78;
    return Semantics(
      button: true,
      label: '${chapter.title}${chapter.subtitle == null ? '' : ', ${chapter.subtitle}'}',
      child: GestureDetector(
        key: ValueKey('chapter_${chapter.id}'),
        onTap: onTap,
        child: Container(
          width: width,
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
          decoration: BoxDecoration(
            color: const Color(0xF2FFF5E3),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFD9C8F5), width: 2),
            boxShadow: Fairy.softShadow(depth: 4),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: width,
                height: pic,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFDCEBFF), Color(0xFFF4E9FF)],
                          ),
                        ),
                      ),
                    ),
                    if (chapter.illustration != null && AssetRegistry.instance.has(chapter.illustration!))
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: GraphicImage(
                            chapter.illustration!,
                            key: ValueKey('chapter_pic_${chapter.id}'),
                            fit: BoxFit.cover,
                            fallback: (_) => const SizedBox.shrink(),
                          ),
                        ),
                      )
                    else
                      Center(
                        child: chapter.towerStage != null && towerLayersAvailable()
                            ? SizedBox(
                                width: pic * 0.92,
                                height: pic * 0.92,
                                child: ZakariaTowerArt(stage: chapter.towerStage!, reduceMotion: true),
                              )
                            : place == null
                            ? Prop(kind: chapter.badge, size: pic * 0.7)
                            : GraphicImage(
                                place.assetId,
                                size: pic * 0.92,
                                fallback: (_) => Prop(kind: place.icon, size: pic * 0.7),
                              ),
                      ),
                    Positioned(
                      right: 4,
                      bottom: 4,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(color: Fairy.or, width: 2),
                        ),
                        child: Prop(kind: chapter.badge, size: pic * 0.22),
                      ),
                    ),
                    Positioned(
                      left: 6,
                      top: 6,
                      child: Container(
                        width: pic * 0.26,
                        height: pic * 0.26,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: t.primary.withValues(alpha: 0.9)),
                        child: NavIcon(Icons.play_arrow_rounded, color: Colors.white, size: pic * 0.2),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              // Hauteur fixe : toutes les cartes d'une rangée s'alignent.
              SizedBox(
                height: (width < 170 ? 15 : 17) * 2.7 + (width < 170 ? 12 : 14) * 1.45,
                child: Column(
                  children: [
                    Text(
                      chapter.title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: kidText(width < 170 ? 15 : 17, t.ink),
                    ),
                    if (chapter.subtitle != null)
                      Text(
                        chapter.subtitle!,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: kidText(width < 170 ? 12 : 14, t.ink.withValues(alpha: 0.75), bold: false),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
