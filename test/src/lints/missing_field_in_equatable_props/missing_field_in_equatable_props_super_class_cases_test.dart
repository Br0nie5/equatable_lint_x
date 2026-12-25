import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'missing_field_in_equatable_props_analysis_rule.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(SuperclassCases);
  }, name: 'MissingFieldInEquatableProps');
}

@reflectiveTest
class SuperclassCases extends MissingFieldInEquatablePropsAnalysisRuleTest {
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
  const EquatableTestClass({this.newField});

  final String? newField;

  @override
  List<Object?> get props => super.props..addAll([]);
}
''',
      [customLint(296, 8, variableName: 'newField')],
    );
  }

  Future<void> test_Should_show_a_lint_if_parent_mixes_in_Equatable() async {
    await assertDiagnostics(
      '''
import 'package:equatable/equatable.dart';

class BaseEquatableClass with Equatable {
  const BaseEquatableClass();

  @override
  List<Object?> get props => [];
}

class EquatableTestClass extends BaseEquatableClass {
  const EquatableTestClass({this.field});

  final String? field;

  @override
  List<Object?> get props => [];
}
''',
      [customLint(278, 5, variableName: 'field')],
    );
  }

  Future<void> test_Should_show_a_lint_if_props_is_not_overridden() async {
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
}
''',
      [customLint(293, 5, variableName: 'field')],
    );
  }
}
