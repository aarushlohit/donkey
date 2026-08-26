import 'package:flutter_test/flutter_test.dart';
import 'package:donkey/core/services/gemini_message_service.dart';
import 'package:donkey/features/tasks/domain/models/task_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('GeminiMessageService Tests', () {
    final service = GeminiMessageService();

    test('Generates offline message pool without crashing', () async {
      final pool = await service.generateMessagePool(
        title: 'Study NPTEL Assignment',
        category: 'Study',
        mascotId: 'mimi',
        count: 3,
      );

      expect(pool.isNotEmpty, isTrue);
      expect(pool.length, greaterThanOrEqualTo(1));
    });

    test('Picks next unused message from candidate pool', () {
      final pool = ['Message 1 🌸', 'Message 2 🫏', 'Message 3 💖'];
      final used = ['Message 1 🌸'];

      final next = service.pickNextMessage(
        pool: pool,
        usedHistory: used,
        mascotId: 'mimi',
        category: 'Study',
        title: 'Study',
      );

      expect(next, equals('Message 2 🫏'));
    });

    test('TaskModel resolvedMessage priority check', () {
      // 1. Circle override takes highest priority
      final circleTask = TaskModel(
        id: '1',
        title: 'Lunch',
        cuteMessage: 'Finish NPTEL now! 😏',
        hiddenGeneratedMessage: 'Time for lunch 🍱',
        circleSenderName: 'Alex',
        messageSource: 'circle',
      );
      expect(circleTask.resolvedMessage, equals('Finish NPTEL now! 😏'));

      // 2. User custom message takes second priority
      final userTask = TaskModel(
        id: '2',
        title: 'Lunch',
        cuteMessage: 'Custom user note 🍜',
        hiddenGeneratedMessage: 'Time for lunch 🍱',
        messageSource: 'user',
      );
      expect(userTask.resolvedMessage, equals('Custom user note 🍜'));

      // 3. Hidden generated message takes third priority
      final geminiTask = TaskModel(
        id: '3',
        title: 'Lunch',
        cuteMessage: '',
        hiddenGeneratedMessage: 'Hidden Gemini lunch reminder 🍱',
        messageSource: 'gemini',
      );
      expect(geminiTask.resolvedMessage, equals('Hidden Gemini lunch reminder 🍱'));
    });
  });
}
