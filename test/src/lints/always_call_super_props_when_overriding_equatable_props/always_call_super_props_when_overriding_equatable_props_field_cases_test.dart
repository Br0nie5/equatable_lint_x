import 'package:test_reflective_loader/test_reflective_loader.dart';

import '''always_call_super_props_when_overriding_equatable_props_analysis_rule.dart''';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(PropsFieldCases);
  }, name: 'AlwaysCallSuperPropsWhenOverridingEquatableProps');
}

@reflectiveTest
class PropsFieldCases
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
  EquatableTestClass({this.field});

  final String? field;

  @override
  late final List<Object?> props = [field];
}
''',
      [customLint(297, 53)],
    );
  }

  Future<void> test_Should_show_a_lint_if_parent_mixes_in_Equatable() async {
    await assertDiagnostics(
      '''
import 'package:equatable/equatable.dart';

class BaseEquatableTestClass with Equatable {
  BaseEquatableTestClass();

  @override
  late final List<Object?> props = [];
}

class EquatableTestClass extends BaseEquatableTestClass {
  EquatableTestClass({this.field});

  final String? field;

  @override
  late final List<Object?> props = [field];
}
''',
      [customLint(294, 53)],
    );
  }
}
