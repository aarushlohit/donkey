import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:donkey/features/mascots/domain/services/character_message_engine.dart';

class GeminiMessageService {
  static final GeminiMessageService _instance = GeminiMessageService._internal();
  factory GeminiMessageService() => _instance;
  GeminiMessageService._internal();

  static const String _defaultModel = 'gemini-1.5-flash';
  static const String _prefsKeyApiKey = 'donkey_gemini_api_key';
  static const String _prefsKeyMessagePool = 'donkey_message_pool_cache';

  String? _apiKeyOverride;

  Future<void> cachePool(String key, List<String> messages) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('${_prefsKeyMessagePool}_$key', messages);
    } catch (_) {}
  }

  Future<List<String>> getCachedPool(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList('${_prefsKeyMessagePool}_$key') ?? [];
    } catch (_) {
      return [];
    }
  }

  Future<String?> getApiKey() async {
    if (_apiKeyOverride != null && _apiKeyOverride!.isNotEmpty) {
      return _apiKeyOverride;
    }
    const envKey = String.fromEnvironment('GEMINI_API_KEY');
    if (envKey.isNotEmpty) return envKey;

    try {
      final prefs = await SharedPreferences.getInstance();
      final storedKey = prefs.getString(_prefsKeyApiKey);
      if (storedKey != null && storedKey.isNotEmpty) return storedKey;
    } catch (_) {}

    return null;
  }

  Future<void> setApiKey(String key) async {
    _apiKeyOverride = key;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKeyApiKey, key);
    } catch (_) {}
  }

  /// Generates a candidate pool of unique reminder messages for a given task.
  Future<List<String>> generateMessagePool({
    required String title,
    required String category,
    required String mascotId,
    int count = 4,
    List<String> existingHistory = const [],
  }) async {
    final apiKey = await getApiKey();

    if (apiKey != null && apiKey.isNotEmpty) {
      try {
        final messages = await _callGeminiForMessages(
          apiKey: apiKey,
          title: title,
          category: category,
          mascotId: mascotId,
          count: count,
        );

        if (messages.isNotEmpty) {
          final unique = _filterAndDeduplicate(messages, existingHistory);
          if (unique.isNotEmpty) {
            return unique;
          }
        }
      } catch (e) {
        debugPrint("GeminiMessageService API call failed (using fallback): $e");
      }
    }

    // Offline / Fallback pool generation
    return _generateFallbackPool(
      title: title,
      category: category,
      mascotId: mascotId,
      count: count,
      existingHistory: existingHistory,
    );
  }

  /// Selects the best next message from a task's pool and marks it used.
  String pickNextMessage({
    required List<String> pool,
    required List<String> usedHistory,
    required String mascotId,
    required String category,
    required String title,
  }) {
    for (final candidate in pool) {
      if (!usedHistory.contains(candidate)) {
        return candidate;
      }
    }
    // If all used, generate a fallback
    return CharacterMessageEngine.getMessageForTask(
      characterId: mascotId,
      category: category,
      title: title,
      preferThanglish: true,
    );
  }

  Future<List<String>> _callGeminiForMessages({
    required String apiKey,
    required String title,
    required String category,
    required String mascotId,
    required int count,
  }) async {
    final companionTone = _getCompanionPersona(mascotId);
    final prompt = """
You are writing notification reminder messages for the cute companion app 'DONKEY'.
Character persona: $companionTone
Task: "$title" (Category: $category)

Requirements:
- Generate $count distinct, short (1-2 sentences), cute, and memorable reminder messages.
- Rotate styles: cute, witty, affectionate, cheesy, motivational, playful, cozy, occasional Thanglish / Tamil-English flair.
- Must be strictly wholesome, family-friendly, and safe.
- NO inappropriate or explicit content.
- Include 1-2 cute emojis per line.
- Return ONLY a raw JSON array of strings, e.g.:
["Message 1 🌸", "Message 2 🫏", "Message 3 💖"]
""";

    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$_defaultModel:generateContent?key=$apiKey',
    );

    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'contents': [
              {
                'parts': [
                  {'text': prompt}
                ]
              }
            ],
            'generationConfig': {
              'temperature': 0.85,
              'maxOutputTokens': 400,
            }
          }),
        )
        .timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final text = data['candidates']?[0]?['content']?['parts']?[0]?['text'] as String?;
      if (text != null) {
        return _parseJsonArray(text);
      }
    }
    return [];
  }

  List<String> _parseJsonArray(String rawText) {
    try {
      final cleaned = rawText.replaceAll('```json', '').replaceAll('```', '').trim();
      final decoded = jsonDecode(cleaned);
      if (decoded is List) {
        return decoded.map((e) => e.toString().trim()).where((s) => s.isNotEmpty).toList();
      }
    } catch (_) {
      // Fallback line-by-line parser
      final lines = rawText.split('\n');
      final list = <String>[];
      for (var l in lines) {
        var clean = l.replaceAll(RegExp(r'^[\d\.\-\*\s\"\\]+'), '').replaceAll('"', '').trim();
        if (clean.isNotEmpty && clean.length > 5) {
          list.add(clean);
        }
      }
      return list;
    }
    return [];
  }

  String _getCompanionPersona(String mascotId) {
    switch (mascotId.toLowerCase()) {
      case 'mimi':
        return "Mimi the Cat: Playful, girlie, witty, affectionate, teasing, charming, uses cute Thanglish ('ponnukutty', 'quick ah mudichiduvom 🐱💗').";
      case 'mochi':
        return "Mochi the Teddy Bear: Cozy, caring, warm bear hugs, soothing comfort, reminding about warm meals and calm breaks 🧸💛.";
      case 'bunny':
        return "Bunny the Rabbit: Soft, gentle, encouraging, health/water/vitamins focused, skincare glow, graceful support 🐰🌸.";
      case 'panda':
        return "Panda the Panda: Sleepy, relaxed, calming, cozy blanket lover, reminders to wind down without stress 🐼🌙.";
      case 'puppy':
        return "Puppy the Dog: Energetic, enthusiastic, motivational, high paws, cheerful workout & study hype 🐶⚡.";
      case 'donkey':
      default:
        return "Donkey: Faithful friend, slightly cheeky, playful roast, cute hooves, loyal companion who reminds you one step at a time 🫏✨.";
    }
  }

  List<String> _filterAndDeduplicate(List<String> candidates, List<String> history) {
    final result = <String>[];
    for (final c in candidates) {
      if (c.trim().isEmpty) continue;
      bool isDuplicate = false;
      for (final h in history) {
        if (_isTooSimilar(c, h)) {
          isDuplicate = true;
          break;
        }
      }
      if (!isDuplicate && !result.contains(c)) {
        result.add(c);
      }
    }
    return result;
  }

  bool _isTooSimilar(String a, String b) {
    final normA = a.toLowerCase().replaceAll(RegExp(r'[^\w\s]'), '');
    final normB = b.toLowerCase().replaceAll(RegExp(r'[^\w\s]'), '');
    if (normA == normB) return true;

    final wordsA = normA.split(RegExp(r'\s+')).toSet();
    final wordsB = normB.split(RegExp(r'\s+')).toSet();
    if (wordsA.isEmpty || wordsB.isEmpty) return false;

    final intersection = wordsA.intersection(wordsB).length;
    final union = wordsA.union(wordsB).length;
    final jaccard = intersection / union;

    return jaccard > 0.75;
  }

  List<String> _generateFallbackPool({
    required String title,
    required String category,
    required String mascotId,
    required int count,
    required List<String> existingHistory,
  }) {
    final candidates = <String>[];
    final templates = CharacterMessageEngine.getTemplatesForCharacter(mascotId);

    // Shuffle and pick
    final shuffled = List.of(templates)..shuffle(Random());
    for (final t in shuffled) {
      if (!existingHistory.contains(t.message)) {
        candidates.add(t.message);
      }
      if (candidates.length >= count) break;
    }

    // If still need more
    if (candidates.length < count) {
      candidates.add(CharacterMessageEngine.getMessageForTask(
        characterId: mascotId,
        category: category,
        title: title,
        preferThanglish: true,
      ));
      candidates.add(CharacterMessageEngine.getMessageForTask(
        characterId: mascotId,
        category: category,
        title: title,
        preferThanglish: false,
      ));
    }

    return candidates.toSet().toList();
  }
}
