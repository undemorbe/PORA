import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:pora/core/features/settings/domain/entity/feedback_kind.dart';
import 'package:pora/core/features/settings/domain/entity/message_entity.dart';
import 'package:pora/core/features/settings/domain/repository/support_repository.dart';
import 'package:pora/core/features/settings/domain/usecase/send_support_msg.dart';
import 'package:pora/core/features/settings/presentation/store/settings_store.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/success.dart';
import 'package:pora/core/internal/extensions/either.dart';

class _FakeSupportRepository implements SupportRepository {
  final sent = <MessageEntity>[];

  @override
  Future<Either<Failure, Success>> sendSupportMessage({
    required MessageEntity message,
  }) async {
    sent.add(message);
    return Left(const NetworkFailure());
  }
}

void main() {
  test('FeedbackKind.emailTitle maps to admin email titles', () {
    expect(FeedbackKind.problem.emailTitle, 'Bug report');
    expect(FeedbackKind.idea.emailTitle, 'Feature idea');
    expect(FeedbackKind.other.emailTitle, 'Feedback');
  });

  group('SettingsStore.sendSupportMessage', () {
    late _FakeSupportRepository repo;

    setUp(() {
      repo = _FakeSupportRepository();
      GetIt.I.registerFactory<SendSupportMsgUseCase>(
        () => SendSupportMsgUseCase(repository: repo),
      );
    });

    tearDown(() => GetIt.I.reset());

    test('uses the kind title and trimmed text', () async {
      final ok = await SettingsStore().sendSupportMessage(
        text: '  boom  ',
        kind: FeedbackKind.problem,
      );
      expect(ok, isFalse);
      expect(repo.sent, [
        const MessageEntity(title: 'Bug report', message: 'boom'),
      ]);
    });

    test('defaults to the other kind', () async {
      await SettingsStore().sendSupportMessage(text: 'hi');
      expect(repo.sent.single.title, 'Feedback');
    });

    test('blank text returns false without calling the use case', () async {
      final ok = await SettingsStore().sendSupportMessage(
        text: '   ',
        kind: FeedbackKind.idea,
      );
      expect(ok, isFalse);
      expect(repo.sent, isEmpty);
    });
  });
}
