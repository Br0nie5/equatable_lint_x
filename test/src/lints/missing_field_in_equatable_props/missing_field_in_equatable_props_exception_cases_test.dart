import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'missing_field_in_equatable_props_analysis_rule.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ExceptionCases);
  }, name: 'MissingFieldInEquatableProps');
}

@reflectiveTest
class ExceptionCases extends MissingFieldInEquatablePropsAnalysisRuleTest {
  Future<void> test_Should_not_show_a_lint_for_a_static_field() async {
    await assertNoDiagnostics('''
import 'package:equatable/equatable.dart';

class EquatableTestClass extends Equatable {
  const EquatableTestClass();

  static const testStatic = false;

  @override
  List<Object?> get props => [];
}
''');
  }

  Future<void> test_Should_not_show_a_lint_if_it_is_ignored() async {
    await assertNoDiagnostics('''
import 'package:equatable/equatable.dart';

class EquatableTestClass extends Equatable {
  const EquatableTestClass({this.field});

  // ignore: missing_field_in_equatable_props
  final String? field;

  @override
  List<Object?> get props => [];
}
''');
  }

  Future<void> test_Should_not_show_a_lint_for_a_getter() async {
    await assertNoDiagnostics('''
import 'package:equatable/equatable.dart';

class EquatableTestClass extends Equatable {
  const EquatableTestClass();

  bool get testGetter => false;

  @override
  List<Object?> get props => [];
}
''');
  }

  Future<void> test_Should_not_show_a_lint_without_Equatable() async {
    await assertNoDiagnostics('''
class NotEquatableTestClass {
  const NotEquatableTestClass({this.field});

  final String? field;
}
''');
  }

  Future<void> test_Should_not_show_a_lint_if_props_has_a_block_body() async {
    await assertNoDiagnostics('''
import 'package:equatable/equatable.dart';

class EquatableTestClass extends Equatable {
  const EquatableTestClass({this.field});

  final String? field;

  @override
  List<Object?> get props {
    return [field];
  }
}
''');
  }
}
