import 'dart:convert';

import 'package:ai_finance_coach/features/coach/data/gemini_tip_explainer.dart';
import 'package:ai_finance_coach/features/coach/domain/entities/coach_tip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const tip = CoachTip(
  kind: CoachTipKind.billCoverage,
  title: 'Keep money aside for upcoming bills',
  reason: 'Bills due are more than the spending account holds.',
  action: 'Keep money aside before optional spending.',
);

void main() {
  test('returns the plain-language text on a good response', () async {
    final explainer = GeminiTipExplainer(
      apiKey: 'test-key',
      client: MockClient((request) async {
        // The prompt must carry the rule figures, nothing invented.
        expect(request.body, contains(tip.title));
        expect(request.body, contains(tip.reason));
        return http.Response(
          jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {'text': 'Your bills are bigger than your spending money.'},
                  ],
                },
              },
            ],
          }),
          200,
        );
      }),
    );
    expect(
      await explainer.explain(tip),
      'Your bills are bigger than your spending money.',
    );
  });

  test('falls back to null when the API fails', () async {
    final explainer = GeminiTipExplainer(
      apiKey: 'test-key',
      client: MockClient((_) async => http.Response('error', 500)),
    );
    expect(await explainer.explain(tip), isNull);
  });

  test('falls back to null on a malformed response', () async {
    final explainer = GeminiTipExplainer(
      apiKey: 'test-key',
      client: MockClient((_) async => http.Response('{}', 200)),
    );
    expect(await explainer.explain(tip), isNull);
  });

  test('no key means no call and no explanation', () async {
    var called = false;
    final explainer = GeminiTipExplainer(
      apiKey: '',
      client: MockClient((_) async {
        called = true;
        return http.Response('{}', 200);
      }),
    );
    expect(await explainer.explain(tip), isNull);
    expect(called, isFalse);
  });
}
