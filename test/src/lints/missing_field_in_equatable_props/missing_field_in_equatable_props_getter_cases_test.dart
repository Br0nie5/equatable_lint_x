import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'missing_field_in_equatable_props_analysis_rule.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(PropsGetterCases);
  }, name: 'MissingFieldInEquatableProps');
}

@reflectiveTest
class PropsGetterCases extends MissingFieldInEquatablePropsAnalysisRuleTest {
  Future<void> test_Should_show_a_lint_if_a_field_is_missing() async {
    await assertDiagnostics(
      '''
import 'package:equatable/equatable.dart';

class EquatableTestClass extends Equatable {
  const EquatableTestClass({this.field});

  final String? field;

  @override
  List<Object?> get props => [];
}
''',
      [customLint(148, 5, variableName: 'field')],
    );
  }

  Future<void> test_Should_show_a_lint_per_field_on_the_same_line() async {
    await assertDiagnostics(
      '''
import 'package:equatable/equatable.dart';

class EquatableTestClass extends Equatable {
  const EquatableTestClass({this.field1, this.field2});

  final String? field1, field2;

  @override
  List<Object?> get props => [];
}
''',
      [
        customLint(162, 6, variableName: 'field1'),
        customLint(170, 6, variableName: 'field2'),
      ],
    );
  }

  Future<void> test_Should_show_a_lint_per_field_on_separate_lines() async {
    await assertDiagnostics(
      '''
import 'package:equatable/equatable.dart';

class EquatableTestClass extends Equatable {
  const EquatableTestClass({this.field1, this.field2});

  final String? field1;

  final String? field2;

  @override
  List<Object?> get props => [];
}
''',
      [
        customLint(162, 6, variableName: 'field1'),
        customLint(187, 6, variableName: 'field2'),
      ],
    );
  }

  Future<void> test_Should_show_a_lint_if_Equatable_is_a_mixin() async {
    await assertDiagnostics(
      '''
import 'package:equatable/equatable.dart';

class EquatableTestClass with Equatable {
  const EquatableTestClass({this.field});

  final String? field;

  @override
  List<Object?> get props => [];
}
''',
      [customLint(145, 5, variableName: 'field')],
    );
  }
}
