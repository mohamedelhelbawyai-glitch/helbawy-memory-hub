import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/learning/domain/entities/learning_link_draft.dart';
import 'package:my_hub/features/learning/domain/entities/learning_topic_draft.dart';
import 'package:my_hub/features/learning/domain/usecases/validate_learning_topic.dart';

void main() {
  const validate = ValidateLearningTopic();
  const valid = LearningTopicDraft(title: 'Dart isolates');

  test('a non-empty title with default blank link row is valid', () {
    final result = validate(valid);
    expect(result, const LearningValidation());
    expect(result.isValid, isTrue);
  });

  test('empty and spaces-only titles fail with titleRequired', () {
    expect(
      validate(const LearningTopicDraft()),
      const LearningValidation(titleRequired: true),
    );
    expect(
      validate(const LearningTopicDraft(title: '   \t\n ')),
      const LearningValidation(titleRequired: true),
    );
    expect(validate(const LearningTopicDraft()).isValid, isFalse);
  });

  for (final link in [
    'http://example.com',
    'http://example.com/guide',
    'https://dart.dev/language/concurrency',
    'HTTP://EXAMPLE.ORG/path?a=1',
    'HTTPS://docs.flutter.dev',
    '  https://example.com/a  ',
  ]) {
    test('isValidWebUrl accepts "$link"', () {
      expect(ValidateLearningTopic.isValidWebUrl(link), isTrue);
    });
  }

  for (final link in [
    '',
    '   ',
    'example.com',
    'ftp://example.com',
    'https://',
    'https://no-host',
    'https://localhost',
    'https://exa mple.com',
    'https:example.com',
  ]) {
    test('isValidWebUrl rejects "$link"', () {
      expect(ValidateLearningTopic.isValidWebUrl(link), isFalse);
    });
  }

  test('blank and whitespace-only link rows are ignored', () {
    const draft = LearningTopicDraft(
      title: 'Dart',
      links: [
        LearningLinkDraft(key: 0, url: ''),
        LearningLinkDraft(key: 1, url: '   '),
        LearningLinkDraft(key: 2, url: ' https://dart.dev '),
      ],
    );
    expect(validate(draft).isValid, isTrue);
  });

  test('mixed valid and invalid link rows flag only the invalid row keys', () {
    const draft = LearningTopicDraft(
      title: 'Dart',
      links: [
        LearningLinkDraft(key: 0, url: 'https://dart.dev'),
        LearningLinkDraft(key: 3, url: 'example.com'),
        LearningLinkDraft(key: 5, url: '   '),
        LearningLinkDraft(key: 7, url: 'https://no-host'),
      ],
    );
    final result = validate(draft);
    expect(result, const LearningValidation(invalidLinkKeys: {3, 7}));
    expect(result.isValid, isFalse);
  });

  test('reports both missing title and invalid link keys together', () {
    const draft = LearningTopicDraft(
      title: '  ',
      links: [LearningLinkDraft(key: 2, url: 'ftp://example.com')],
    );
    expect(
      validate(draft),
      const LearningValidation(titleRequired: true, invalidLinkKeys: {2}),
    );
  });

  test('LearningValidation supports value equality and hashCode', () {
    const a = LearningValidation(titleRequired: true, invalidLinkKeys: {1, 2});
    const b = LearningValidation(titleRequired: true, invalidLinkKeys: {2, 1});
    const c = LearningValidation(titleRequired: true, invalidLinkKeys: {1});
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a == c, isFalse);
  });
}
