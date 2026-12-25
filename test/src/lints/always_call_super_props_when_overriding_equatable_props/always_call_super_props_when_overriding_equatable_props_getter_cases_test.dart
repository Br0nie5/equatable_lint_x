import 'package:test_reflective_loader/test_reflective_loader.dart';

import '''always_call_super_props_when_overriding_equatable_props_analysis_rule.dart''';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(PropsGetterCases);
  }, name: 'AlwaysCallSuperPropsWhenOverridingEquatableProps');
}

@reflectiveTest
class PropsGetterCases
    extends AlwaysCallSuperPropsWhenOverridingEquatablePropsAnalysisRuleTest {
  Future<void> test_Should_show_a_lint_if_parent_extends_Equatable() async {
    await assertDiagnostics(
      '''
import 'package:equatable/equatable.dart';

class BaseEquatableTestClass extends Equatable {
  const BaseEquatableTestClass();

  @override
  List<Object?> get props => [];
}

class EquatableTestClass extends BaseEquatableTestClass {
  const EquatableTestClass({this.field});

  final String? field;

  @override
  List<Object?> get props => [field];
}
''',
      [customLint(303, 47)],
    );
  }

  Future<void> test_Should_show_a_lint_if_parent_mixes_in_Equatable() async {
    await assertDiagnostics(
      '''
import 'package:equatable/equatable.dart';

class BaseEquatableTestClass with Equatable {
  const BaseEquatableTestClass();

  @override
  List<Object?> get props => [];
}

class EquatableTestClass extends BaseEquatableTestClass {
  const EquatableTestClass({this.field});

  final String? field;

  @override
  List<Object?> get props => [field];
}
''',
      [customLint(300, 47)],
    );
  }
}
