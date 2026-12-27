import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:question_bank_module/question_bank.dart';

/// O banco embarcado é a única fonte de conteúdo no primeiro launch: se o
/// asset sair do padrão, o app abre vazio. Aqui ele é conferido no CI.
void main() {
  const dir = 'assets/question_bank';
  final bytes = File('$dir/questions.json').readAsBytesSync();
  final manifestJson =
      jsonDecode(File('$dir/manifest.json').readAsStringSync())
          as Map<String, dynamic>;
  final manifest = BankManifest.fromJson(manifestJson);
  final questions = [
    for (final q in jsonDecode(utf8.decode(bytes)) as List)
      Question.fromJson(q as Map<String, dynamic>),
  ];

  test('checksum e contagem batem com o manifest', () {
    expect(sha256.convert(bytes).toString(), manifest.checksum);
    expect(questions, hasLength(manifest.count));
  });

  test('ids são únicos e toda questão tem 5 alternativas distintas', () {
    expect(questions.map((q) => q.id).toSet(), hasLength(questions.length));
    for (final q in questions) {
      expect(q.options.toSet(), hasLength(5), reason: q.id);
      expect(q.correctIndex, inInclusiveRange(0, 4), reason: q.id);
      expect(q.explanation.trim(), isNotEmpty, reason: q.id);
    }
  });

  test('toda questão vem de uma fonte declarada no manifest', () {
    final declared = {
      for (final s in manifestJson['sources'] as List)
        (s as Map<String, dynamic>)['id'],
    };
    expect(declared, containsAll(questions.map((q) => q.source).toSet()));
  });
}
