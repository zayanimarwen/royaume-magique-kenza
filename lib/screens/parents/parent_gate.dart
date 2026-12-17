/// Porte de l'espace parents : code (4 à 6 chiffres) + multiplication qu'un
/// enfant de 5 ans ne sait pas résoudre, clavier mélangé, temporisation après
/// 3 échecs, réinitialisation du code par 3 calculs plus difficiles.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import 'parents_common.dart';

enum _Mode { create, confirm, unlock, forgot }

enum _Field { pin, answer }

class _Question {
  final String text;
  final int answer;
  const _Question(this.text, this.answer);
}

class ParentGateScreen extends ConsumerStatefulWidget {
  const ParentGateScreen({super.key});
  @override
  ConsumerState<ParentGateScreen> createState() => _ParentGateScreenState();
}

class _ParentGateScreenState extends ConsumerState<ParentGateScreen> {
  final _rng = math.Random();
  late final List<int> _keys = List<int>.generate(10, (i) => i)..shuffle(_rng);
  late _Mode _mode;
  _Field _field = _Field.pin;
  String _pin = '';
  String _firstPin = '';
  String _answer = '';
  String? _error;
  late _Question _question;
  List<_Question> _forgotQuestions = const [];
  int _forgotIndex = 0;
  int _failures = 0;
  int _lockRemaining = 0; // secondes d'attente restantes
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    final app = ref.read(appProvider);
    safeAudio(app.audio.stopAll);
    _mode = app.parent.pin.isEmpty ? _Mode.create : _Mode.unlock;
    _question = _multiplication();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  _Question _multiplication() {
    final a = 6 + _rng.nextInt(4), b = 6 + _rng.nextInt(4);
    return _Question('$a × $b', a * b);
  }

  List<_Question> _hardQuestions() {
    final a = 12 + _rng.nextInt(8), b = 6 + _rng.nextInt(4);
    final c = 47 + _rng.nextInt(40), d = 28 + _rng.nextInt(19);
    final e = 13 + _rng.nextInt(7), f = 7 + _rng.nextInt(3);
    return [_Question('$a × $b', a * b), _Question('$c + $d − 19', c + d - 19), _Question('${e * f} ÷ $f', e)];
  }

  bool get _locked => _lockRemaining > 0;

  void _fail(String message) {
    _failures++;
    _pin = '';
    _answer = '';
    _field = _Field.pin;
    if (_mode == _Mode.forgot) {
      _forgotQuestions = _hardQuestions();
      _forgotIndex = 0;
      _field = _Field.answer;
    } else {
      _question = _multiplication();
    }
    if (_failures >= 3) {
      _failures = 0;
      _lockRemaining = 30;
      _error = null;
      _ticker?.cancel();
      _ticker = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) return;
        setState(() => _lockRemaining--);
        if (_lockRemaining <= 0) t.cancel();
      });
    } else {
      _error = message;
    }
  }

  void _digit(int d) {
    if (_locked) return;
    setState(() {
      _error = null;
      if (_field == _Field.pin) {
        if (_pin.length < 6) _pin += '$d';
      } else if (_answer.length < 4) {
        _answer += '$d';
      }
    });
  }

  void _backspace() {
    setState(() {
      if (_field == _Field.pin) {
        if (_pin.isNotEmpty) _pin = _pin.substring(0, _pin.length - 1);
      } else if (_answer.isNotEmpty) {
        _answer = _answer.substring(0, _answer.length - 1);
      }
    });
  }

  void _submit() {
    if (_locked) return;
    final app = ref.read(appProvider);
    var enter = false;
    setState(() {
      switch (_mode) {
        case _Mode.create:
          if (_pin.length < 4) {
            _error = 'Le code doit comporter de 4 à 6 chiffres.';
            return;
          }
          _firstPin = _pin;
          _pin = '';
          _mode = _Mode.confirm;
          _error = null;
        case _Mode.confirm:
          if (_pin != _firstPin) {
            _error = 'Les deux codes ne correspondent pas. Recommencez.';
            _pin = '';
            _firstPin = '';
            _mode = _Mode.create;
            return;
          }
          app.updateParent(app.parent.copyWith(pin: hashPin(_pin)));
          enter = true;
        case _Mode.unlock:
          if (_field == _Field.pin && _answer.isEmpty) {
            if (_pin.length < 4) {
              _error = 'Saisissez votre code (4 à 6 chiffres).';
              return;
            }
            _field = _Field.answer;
            return;
          }
          final okPin = pinMatches(app.parent.pin, _pin);
          final okAnswer = int.tryParse(_answer) == _question.answer;
          if (okPin && okAnswer) {
            enter = true;
          } else {
            _fail(!okPin ? 'Code incorrect.' : 'Résultat du calcul incorrect.');
          }
        case _Mode.forgot:
          if (_answer.isEmpty) return;
          if (int.tryParse(_answer) != _forgotQuestions[_forgotIndex].answer) {
            _fail('Réponse incorrecte. Nouvelles questions.');
            return;
          }
          _answer = '';
          _forgotIndex++;
          if (_forgotIndex >= _forgotQuestions.length) {
            _mode = _Mode.create;
            _field = _Field.pin;
            _pin = '';
            _error = null;
          }
      }
    });
    if (enter) {
      ParentAccess.grant();
      _ticker?.cancel();
      context.go('/parents/home');
    }
  }

  void _startForgot() {
    setState(() {
      _mode = _Mode.forgot;
      _forgotQuestions = _hardQuestions();
      _forgotIndex = 0;
      _field = _Field.answer;
      _answer = '';
      _pin = '';
      _error = null;
    });
  }

  void _cancelForgot() {
    setState(() {
      _mode = ref.read(appProvider).parent.pin.isEmpty ? _Mode.create : _Mode.unlock;
      _field = _Field.pin;
      _answer = '';
      _pin = '';
      _error = null;
    });
  }

  String get _title => switch (_mode) {
    _Mode.create => 'Créer le code parent',
    _Mode.confirm => 'Confirmer le code parent',
    _Mode.unlock => 'Espace parents',
    _Mode.forgot => 'Code oublié',
  };

  String get _subtitle => switch (_mode) {
    _Mode.create => 'Choisissez un code de 4 à 6 chiffres. Il protège les réglages et les données.',
    _Mode.confirm => 'Saisissez le même code une seconde fois.',
    _Mode.unlock => 'Saisissez votre code, puis le résultat du calcul.',
    _Mode.forgot =>
      'Pour définir un nouveau code, répondez à 3 calculs. Les données et la progression sont conservées.',
  };

  Widget _display(String label, String value, {required bool obscure, required _Field field, Key? key}) {
    final cs = Theme.of(context).colorScheme;
    final selected = _field == field;
    return InkWell(
      key: key,
      borderRadius: BorderRadius.circular(12),
      onTap: () => setState(() => _field = field),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? cs.primary : cs.outlineVariant, width: selected ? 2 : 1),
        ),
        child: Row(
          children: [
            Expanded(child: Text(label, style: Theme.of(context).textTheme.bodyLarge)),
            Text(
              value.isEmpty ? '—' : (obscure ? '•' * value.length : value),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(letterSpacing: 4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _keypad() {
    Widget key(Widget child, VoidCallback onTap, {Key? k, String? semantics}) => Padding(
      padding: const EdgeInsets.all(5),
      child: SizedBox(
        width: 76,
        height: 60,
        child: FilledButton.tonal(
          key: k,
          onPressed: _locked ? null : onTap,
          style: FilledButton.styleFrom(padding: EdgeInsets.zero),
          child: Semantics(label: semantics, child: child),
        ),
      ),
    );
    Widget digit(int d) =>
        key(Text('$d', style: const TextStyle(fontSize: 24)), () => _digit(d), k: ValueKey('gate_key_$d'));
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var r = 0; r < 3; r++)
          Row(mainAxisSize: MainAxisSize.min, children: [for (var c = 0; c < 3; c++) digit(_keys[r * 3 + c])]),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            key(const Icon(Icons.backspace_outlined), _backspace, k: const ValueKey('gate_back'), semantics: 'Effacer'),
            digit(_keys[9]),
            key(const Icon(Icons.check), _submit, k: const ValueKey('gate_ok'), semantics: 'Valider'),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appProvider);
    final theme = Theme.of(context);
    final fields = <Widget>[
      if (_mode == _Mode.create || _mode == _Mode.confirm)
        _display(
          _mode == _Mode.create ? 'Nouveau code' : 'Confirmation',
          _pin,
          obscure: true,
          field: _Field.pin,
          key: const ValueKey('gate_pin'),
        ),
      if (_mode == _Mode.unlock) ...[
        _display('Code parent', _pin, obscure: true, field: _Field.pin, key: const ValueKey('gate_pin')),
        const SizedBox(height: 8),
        _display(
          'Combien font ${_question.text} ?',
          _answer,
          obscure: false,
          field: _Field.answer,
          key: const ValueKey('gate_answer'),
        ),
      ],
      if (_mode == _Mode.forgot)
        _display(
          'Question ${_forgotIndex + 1} / 3 : ${_forgotQuestions[_forgotIndex].text} = ?',
          _answer,
          obscure: false,
          field: _Field.answer,
          key: const ValueKey('gate_answer'),
        ),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
        leading: IconButton(
          tooltip: 'Retour au jeu',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.lock_outline, size: 40, color: theme.colorScheme.primary),
                  const SizedBox(height: 8),
                  Text(_subtitle, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 16),
                  ...fields,
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 40,
                    child: Center(
                      child: Text(
                        _locked ? 'Trop d’essais. Réessayez dans $_lockRemaining s.' : (_error ?? ''),
                        key: const ValueKey('gate_error'),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  ),
                  Center(child: _keypad()),
                  const SizedBox(height: 12),
                  if (_mode == _Mode.unlock) TextButton(onPressed: _startForgot, child: const Text('Code oublié ?')),
                  if (_mode == _Mode.forgot) TextButton(onPressed: _cancelForgot, child: const Text('Annuler')),
                  if (_mode == _Mode.unlock)
                    Text(
                      'Les chiffres du clavier sont mélangés à chaque ouverture. '
                      'Après 3 erreurs, il faut patienter 30 secondes.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
