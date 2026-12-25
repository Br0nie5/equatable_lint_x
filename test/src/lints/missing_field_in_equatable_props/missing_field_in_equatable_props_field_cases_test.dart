import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'missing_field_in_equatable_props_analysis_rule.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(PropsFieldCases);
  }, name: 'MissingFieldInEquatableProps');
}

@reflectiveTest
class PropsFieldCases extends MissingFieldInEquatablePropsAnalysisRuleTest {
  Future<void> test_Should_show_a_lint_if_a_field_is_missing() async {
    await assertDiagnostics(
      '''
import 'package:equatable/equatable.dart';

class EquatableTestClass extends Equatable {
  EquatableTestClass({this.field});

  final String? field;

  @override
  late final List<Object?> props = [];
}
''',
      [customLint(142, 5, variableName: 'field')],
    );
  }

  Future<void> test_Should_show_a_lint_per_field_on_the_same_line() async {
    await assertDiagnostics(
      '''
import 'package:equatable/equatable.dart';

class EquatableTestClass extends Equatable {
  EquatableTestClass({this.field1, this.field2});

  final String? field1, field2;

  @override
  late final List<Object?> props = [];
}
''',
      [
        customLint(156, 6, variableName: 'field1'),
        customLint(164, 6, variableName: 'field2'),
      ],
    );
  }

  Future<void> test_Should_show_a_lint_per_field_on_separate_lines() async {
    await assertDiagnostics(
      '''
import 'package:equatable/equatable.dart';

class EquatableTestClass extends Equatable {
  EquatableTestClass({this.field1, this.field2});

  final String? field1;

  final String? field2;

  @override
  late final List<Object?> props = [];
}
''',
      [
        customLint(156, 6, variableName: 'field1'),
        customLint(181, 6, variableName: 'field2'),
      ],
    );
  }

  Future<void> test_Should_show_a_lint_if_Equatable_is_a_mixin() async {
    await assertDiagnostics(
      '''
import 'package:equatable/equatable.dart';

class EquatableTestClass with Equatable {
  EquatableTestClass({this.field});

  final String? field;

  @override
  late final List<Object?> props = [];
}
''',
      [customLint(139, 5, variableName: 'field')],
    );
  }
}
