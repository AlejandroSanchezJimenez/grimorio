import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum RollMode {
  normal('Normal'),
  advantage('Ventaja'),
  disadvantage('Desventaja');

  const RollMode(this.label);
  final String label;
}

@immutable
class DiceRollResult {
  const DiceRollResult({
    required this.label,
    required this.expression,
    required this.rolls,
    required this.modifier,
    required this.total,
    required this.timestamp,
    this.mode = RollMode.normal,
    this.chosenRoll,
    this.isCrit = false,
    this.isFumble = false,
    this.damageExpression,
  });

  final String label;
  final String expression;
  final List<int> rolls;
  final int modifier;
  final int total;
  final DateTime timestamp;
  final RollMode mode;
  final int? chosenRoll;
  final bool isCrit;
  final bool isFumble;
  final String? damageExpression;

  String get breakdown {
    final rollsText = rolls.join(', ');
    final modText = modifier == 0
        ? ''
        : (modifier > 0 ? ' + $modifier' : ' - ${modifier.abs()}');
    if (mode != RollMode.normal && chosenRoll != null) {
      return '[$rollsText] → $chosenRoll$modText';
    }
    return '[$rollsText]$modText';
  }
}

class DiceRoller {
  DiceRoller([Random? random]) : _random = random ?? Random();

  final Random _random;

  DiceRollResult rollD20({
    required String label,
    required int modifier,
    RollMode mode = RollMode.normal,
    String? damageExpression,
  }) {
    final r1 = _random.nextInt(20) + 1;
    final rolls = <int>[r1];
    int chosen = r1;

    if (mode != RollMode.normal) {
      final r2 = _random.nextInt(20) + 1;
      rolls.add(r2);
      chosen = mode == RollMode.advantage ? max(r1, r2) : min(r1, r2);
    }

    final modStr = modifier >= 0 ? '+$modifier' : '$modifier';
    return DiceRollResult(
      label: label,
      expression: '1d20$modStr',
      rolls: rolls,
      chosenRoll: chosen,
      modifier: modifier,
      total: chosen + modifier,
      timestamp: DateTime.now(),
      mode: mode,
      isCrit: chosen == 20,
      isFumble: chosen == 1,
      damageExpression: damageExpression,
    );
  }

  /// Parsea expresiones como "1d8+3 perf.", "2d6", "1d4-1 cort." o "+5".
  static int parseSignedInt(String text) {
    final match = RegExp(r'([+-]?\d+)').firstMatch(text.trim());
    if (match == null) return 0;
    return int.tryParse(match.group(1)!) ?? 0;
  }

  DiceRollResult rollExpression({
    required String label,
    required String expression,
  }) {
    final regex = RegExp(r'(\d+)d(\d+)(?:\s*([+-]\s*\d+))?');
    final match = regex.firstMatch(expression.trim());

    if (match == null) {
      final flat = parseSignedInt(expression);
      return DiceRollResult(
        label: label,
        expression: expression,
        rolls: [flat],
        modifier: 0,
        total: flat,
        timestamp: DateTime.now(),
      );
    }

    final count = (int.tryParse(match.group(1)!) ?? 1).clamp(1, 50);
    final sides = (int.tryParse(match.group(2)!) ?? 6).clamp(2, 100);
    final modRaw = match.group(3)?.replaceAll(' ', '') ?? '';
    final mod = modRaw.isEmpty ? 0 : (int.tryParse(modRaw) ?? 0);

    final rolls = List.generate(count, (_) => _random.nextInt(sides) + 1);
    final sum = rolls.fold<int>(0, (a, b) => a + b) + mod;

    return DiceRollResult(
      label: label,
      expression: '${count}d$sides${mod == 0 ? '' : (mod > 0 ? '+$mod' : '$mod')}',
      rolls: rolls,
      modifier: mod,
      total: sum,
      timestamp: DateTime.now(),
    );
  }
}

class RollHistoryNotifier extends Notifier<List<DiceRollResult>> {
  final _roller = DiceRoller();

  @override
  List<DiceRollResult> build() => const [];

  DiceRollResult rollD20({
    required String label,
    required int modifier,
    RollMode mode = RollMode.normal,
    String? damageExpression,
  }) {
    final result = _roller.rollD20(
      label: label,
      modifier: modifier,
      mode: mode,
      damageExpression: damageExpression,
    );
    state = [result, ...state].take(12).toList();
    return result;
  }

  DiceRollResult rollExpression({
    required String label,
    required String expression,
  }) {
    final result = _roller.rollExpression(
      label: label,
      expression: expression,
    );
    state = [result, ...state].take(12).toList();
    return result;
  }

  void clear() => state = const [];
}

final rollHistoryProvider =
    NotifierProvider<RollHistoryNotifier, List<DiceRollResult>>(
  RollHistoryNotifier.new,
);
