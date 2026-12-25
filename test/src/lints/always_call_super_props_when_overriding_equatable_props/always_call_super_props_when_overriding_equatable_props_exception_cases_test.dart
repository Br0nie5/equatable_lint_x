import 'package:test_reflective_loader/test_reflective_loader.dart';

import '''always_call_super_props_when_overriding_equatable_props_analysis_rule.dart''';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ExceptionCases);
  }, name: 'AlwaysCallSuperPropsWhenOverridingEquatableProps');
}

@reflectiveTest
class ExceptionCases
    extends AlwaysCallSuperPropsWhenOverridingEquatablePropsAnalysisRuleTest {
  Future<void> test_Should_not_show_a_lint_if_class_extends_Equatable() async {
    await assertNoDiagnostics('''
import 'package:equatable/equatable.dart';

class BaseEquatableTestClass extends Equatable {
  const BaseEquatableTestClass();

  @override
  List<Object?> get props => [];
}
''');
  }

  Future<void> test_Should_not_show_a_lint_if_class_mixes_in_Equatable() async {
    await assertNoDiagnostics('''
import 'package:equatable/equatable.dart';

class BaseEquatableTestClass with Equatable {
  const BaseEquatableTestClass();

  @override
  List<Object?> get props => [];
}
''');
  }
}
