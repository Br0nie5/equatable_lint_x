import 'package:equatable_lint_x/src/utils/parse_array_elements_from_string.dart';
import 'package:test/test.dart';

void main() {
  group('parseArrayElementsFromString', () {
    const testElements = [
      _TestElement(
        description: 'Should parse two fields into a two-element array',
        input: '[firstField, secondField]',
        correctAnswer: ['firstField', 'secondField'],
      ),
      _TestElement(
        description:
            'Should parse two fields on separate lines into a two-element '
            'array',
        input: '''
[
  firstField,
  secondField
]
''',
        correctAnswer: ['firstField', 'secondField'],
      ),
      _TestElement(
        description:
            'Should put the elements of every array inside a single array',
        input: '[firstField, secondField].addAll([thirdField, fourthField])',
        correctAnswer: [
          'firstField',
          'secondField',
          'thirdField',
          'fourthField',
        ],
      ),
      _TestElement(
        description: 'Should return an empty array if the input has no array',
        input: 'random string without any array',
        correctAnswer: [],
      ),
      _TestElement(
        description:
            'Should return an empty array if the array in the input is empty',
        input: '[]',
        correctAnswer: [],
      ),
      _TestElement(
        description: 'Should ignore strings outside the array in the input',
        input: 'some string then an array [my value] then some other string',
        correctAnswer: ['my value'],
      ),
    ];

    for (final testElement in testElements) {
      test(testElement.description, () {
        expect(
          parseArrayElementsFromString(testElement.input),
          testElement.correctAnswer,
        );
      });
    }
  });
}

class _TestElement {
  const _TestElement({
    required this.description,
    required this.input,
    required this.correctAnswer,
  });

  final String description;
  final String input;
  final List<String> correctAnswer;
}
