import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:equatable_lint_x/src/lints/always_call_super_props_when_overriding_equatable_props/fixes/call_super_props_when_overriding_equatable_props.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../../../utils/fix_assertions.dart';
import '../../../../utils/node_to_fix.dart';
import '''../always_call_super_props_when_overriding_equatable_props_analysis_rule.dart''';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(CallSuperPropsWhenOverridingEquatablePropsTest);
  });
}

@reflectiveTest
class CallSuperPropsWhenOverridingEquatablePropsTest
    extends AlwaysCallSuperPropsWhenOverridingEquatablePropsAnalysisRuleTest {
  Future<void> test_Should_call_super_in_the_props_getter() async {
    await assertFix(
      CallSuperPropsWhenOverridingEquatableProps.new,
      code:
          '''
import 'package:equatable/equatable.dart';

class Person extends Equatable {
  const Person();

  @override
  List<Object?> get props => [];
}

class Employee extends Person {
  const Employee(this.company);

  final String company;

  $nodeToFixStart@override
  List<Object?> get props => [company];$nodeToFixEnd
}
''',
      fixedCode: '''
import 'package:equatable/equatable.dart';

class Person extends Equatable {
  const Person();

  @override
  List<Object?> get props => [];
}

class Employee extends Person {
  const Employee(this.company);

  final String company;

  @override
  List<Object?> get props => [...super.props, company];
}
''',
    );
  }

  Future<void> test_Should_call_super_in_the_props_field() async {
    await assertFix(
      CallSuperPropsWhenOverridingEquatableProps.new,
      code:
          '''
import 'package:equatable/equatable.dart';

class Person extends Equatable {
  @override
  List<Object?> get props => [];
}

class Employee extends Person {
  Employee(this.company);

  final String company;

  $nodeToFixStart@override
  late final List<Object?> props = [company];$nodeToFixEnd
}
''',
      fixedCode: '''
import 'package:equatable/equatable.dart';

class Person extends Equatable {
  @override
  List<Object?> get props => [];
}

class Employee extends Person {
  Employee(this.company);

  final String company;

  @override
  late final List<Object?> props = [...super.props, company];
}
''',
    );
  }

  Future<void> test_Should_call_super_in_a_block_body() async {
    await assertFix(
      CallSuperPropsWhenOverridingEquatableProps.new,
      code:
          '''
import 'package:equatable/equatable.dart';

class Person extends Equatable {
  const Person();

  @override
  List<Object?> get props => [];
}

class Employee extends Person {
  const Employee(this.company);

  final String company;

  $nodeToFixStart@override
  List<Object?> get props {
    return [company];
  }$nodeToFixEnd
}
''',
      fixedCode: '''
import 'package:equatable/equatable.dart';

class Person extends Equatable {
  const Person();

  @override
  List<Object?> get props => [];
}

class Employee extends Person {
  const Employee(this.company);

  final String company;

  @override
  List<Object?> get props {return [...super.props, company];}
}
''',
    );
  }

  Future<void> test_Should_only_call_super_if_props_is_empty() async {
    await assertFix(
      CallSuperPropsWhenOverridingEquatableProps.new,
      code:
          '''
import 'package:equatable/equatable.dart';

class Person extends Equatable {
  const Person();

  @override
  List<Object?> get props => [];
}

class Employee extends Person {
  const Employee(this.company);

  final String company;

  $nodeToFixStart@override
  List<Object?> get props => [];$nodeToFixEnd
}
''',
      fixedCode: '''
import 'package:equatable/equatable.dart';

class Person extends Equatable {
  const Person();

  @override
  List<Object?> get props => [];
}

class Employee extends Person {
  const Employee(this.company);

  final String company;

  @override
  List<Object?> get props => [...super.props];
}
''',
    );
  }

  void test_Should_tell_the_user_what_it_does() {
    final fix = CallSuperPropsWhenOverridingEquatableProps(
      context: StubCorrectionProducerContext.instance,
    );

    expect(
      fix.fixKind.message,
      'Call super.props in the equatable props '
      'field or getter.',
    );
  }

  void test_Should_apply_to_a_single_location() {
    final fix = CallSuperPropsWhenOverridingEquatableProps(
      context: StubCorrectionProducerContext.instance,
    );

    expect(fix.applicability, CorrectionApplicability.singleLocation);
  }
}
