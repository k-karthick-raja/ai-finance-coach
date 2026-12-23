import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../domain/entities/coach_tip.dart';
import '../domain/services/tip_explainer.dart';

/// Explains coach tips with the Gemini API.
///
/// Code calculates, AI explains: the prompt carries the tip exactly as
/// the rule engine worked it out and asks for a plain-language version
/// using only those figures. Any failure — no key, no network, a bad
/// response — returns null and the rule-based text stays on screen.
///
/// The key comes from --dart-define=GEMINI_API_KEY=... at run time and
/// is never stored in the repo. Only demo-data tips are sent.
class GeminiTipExplainer implements TipExplainer {
  GeminiTipExplainer({
    http.Client? client,
    this.apiKey = const String.fromEnvironment('GEMINI_API_KEY'),
    this.model = 'gemini-3.5-flash-lite',
  }) : _client = client ?? http.Client();

  final http.Client _client;

  /// Gemini API key, supplied with --dart-define. Empty means no AI.
  final String apiKey;

  /// Gemini model used for explanations.
  final String model;

  @override
  Future<String?> explain(CoachTip tip) async {
    if (apiKey.isEmpty) return null;
    try {
      final response = await _client
          .post(
            Uri.parse(
              'https://generativelanguage.googleapis.com/v1beta/models/'
              '$model:generateContent?key=$apiKey',
            ),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'contents': [
                {
                  'parts': [
                    {'text': _prompt(tip)},
                  ],
                },
              ],
            }),
          )
          .timeout(const Duration(seconds: 60));
      if (response.statusCode != 200) {
        // Status only — never log the key or the request URL.
        debugPrint(
          'Gemini explain failed: HTTP ${response.statusCode} '
          '(model $model), falling back to rule text.',
        );
        return null;
      }
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final candidates = decoded['candidates'] as List<dynamic>?;
      if (candidates == null || candidates.isEmpty) return null;
      final content =
          (candidates.first as Map<String, dynamic>)['content']
              as Map<String, dynamic>?;
      final parts = content?['parts'] as List<dynamic>?;
      if (parts == null || parts.isEmpty) return null;
      final text =
          ((parts.first as Map<String, dynamic>)['text'] as String?)?.trim();
      return (text == null || text.isEmpty) ? null : text;
    } on Object catch (error) {
      debugPrint(
        'Gemini explain failed: ${error.runtimeType}, '
        'falling back to rule text.',
      );
      return null;
    }
  }

  String _prompt(CoachTip tip) {
    return 'Explain this money tip in two short, plain sentences for a '
        'beginner. Use only the figures given — do not add new numbers, '
        'do not change the action, and do not give extra advice.\n\n'
        'Title: ${tip.title}\n'
        'Reason: ${tip.reason}\n'
        'Action: ${tip.action}';
  }
}
