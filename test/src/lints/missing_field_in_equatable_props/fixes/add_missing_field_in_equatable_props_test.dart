import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:equatable_lint_x/src/lints/missing_field_in_equatable_props/fixes/add_missing_field_in_equatable_props.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../../../utils/fix_assertions.dart';
import '../../../../utils/node_to_fix.dart';
import '../missing_field_in_equatable_props_analysis_rule.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AddMissingFieldInEquatablePropsFixTest);
    defineReflectiveTests(AddAllMissingFieldInEquatablePropsFixTest);
  });
}

@reflectiveTest
class AddMissingFieldInEquatablePropsFixTest
    extends MissingFieldInEquatablePropsAnalysisRuleTest {
  Future<void> test_Should_add_the_field_to_the_props_getter() async {
    await assertFix(
      AddMissingFieldInEquatablePropsFix.new,
      code:
          '''
import 'package:equatable/equatable.dart';

class Person extends Equatable {
  const Person(this.name, this.age, this.city);

  final String name;

  final int ${nodeToFixStart}age$nodeToFixEnd;

  final String city;

  @override
  List<Object?> get props => [name];
}
''',
      fixedCode: '''
import 'package:equatable/equatable.dart';

class Person extends Equatable {
  const Person(this.name, this.age, this.city);

  final String name;

  final int age;

  final String city;

  @override
  List<Object?> get props => [name, age];
}
''',
    );
  }

  Future<void> test_Should_add_the_field_to_the_props_field() async {
    await assertFix(
      AddMissingFieldInEquatablePropsFix.new,
      code:
          '''
import 'package:equatable/equatable.dart';

class Person extends Equatable {
  Person(this.name);

  final String ${nodeToFixStart}name$nodeToFixEnd;

  @override
  late final List<Object?> props = [];
}
''',
      fixedCode: '''
import 'package:equatable/equatable.dart';

class Person extends Equatable {
  Person(this.name);

  final String name;

  @override
  late final List<Object?> props = [name];
}
''',
    );
  }

  Future<void> test_Should_keep_the_fields_of_a_block_body() async {
    await assertFix(
      AddMissingFieldInEquatablePropsFix.new,
      code:
          '''
import 'package:equatable/equatable.dart';

class Person extends Equatable {
  const Person(this.name, this.age);

  final String name;

  final int ${nodeToFixStart}age$nodeToFixEnd;

  @override
  List<Object?> get props {
    // The age is compared too.
    return [name];
  }
}
''',
      fixedCode: '''
import 'package:equatable/equatable.dart';

class Person extends Equatable {
  const Person(this.name, this.age);

  final String name;

  final int age;

  @override
  List<Object?> get props {
    // The age is compared too.
    return [name, age];
  }
}
''',
    );
  }

  Future<void> test_Should_keep_the_trailing_comma() async {
    await assertFix(
      AddMissingFieldInEquatablePropsFix.new,
      code:
          '''
import 'package:equatable/equatable.dart';

class Person extends Equatable {
  const Person(this.name, this.age);

  final String name;

  final int ${nodeToFixStart}age$nodeToFixEnd;

  @override
  List<Object?> get props => [
    name, // The full name.
  ];
}
''',
      fixedCode: '''
import 'package:equatable/equatable.dart';

class Person extends Equatable {
  const Person(this.name, this.age);

  final String name;

  final int age;

  @override
  List<Object?> get props => [
    name, age, // The full name.
  ];
}
''',
    );
  }

  Future<void> test_Should_remove_the_const_of_the_list() async {
    await assertFix(
      AddMissingFieldInEquatablePropsFix.new,
      code:
          '''
import 'package:equatable/equatable.dart';

class Person extends Equatable {
  const Person(this.name, this.age);

  final String name;

  final int ${nodeToFixStart}age$nodeToFixEnd;

  @override
  List<Object?> get props => const <Object?>[];
}
''',
      fixedCode: '''
import 'package:equatable/equatable.dart';

class Person extends Equatable {
  const Person(this.name, this.age);

  final String name;

  final int age;

  @override
  List<Object?> get props => <Object?>[age];
}
''',
    );
  }

  Future<void> test_Should_change_nothing_if_props_has_no_list() async {
    await assertNoFix(
      AddMissingFieldInEquatablePropsFix.new,
      code:
          '''
import 'package:equatable/equatable.dart';

class Person extends Equatable {
  const Person(this.name, this.age);

  final String name;

  final int ${nodeToFixStart}age$nodeToFixEnd;

  @override
  List<Object?> get props => List.empty();
}
''',
    );
  }

  Future<void> test_Should_create_the_missing_props() async {
    await assertFix(
      AddMissingFieldInEquatablePropsFix.new,
      code:
          '''
import 'package:equatable/equatable.dart';

class Person extends Equatable {
  const Person(this.name);

  final String ${nodeToFixStart}name$nodeToFixEnd;
}
''',
      fixedCode: '''
import 'package:equatable/equatable.dart';

class Person extends Equatable {
  const Person(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}
''',
    );
  }

  Future<void> test_Should_call_super_in_the_props_of_a_subclass() async {
    await assertFix(
      AddMissingFieldInEquatablePropsFix.new,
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

  final String ${nodeToFixStart}company$nodeToFixEnd;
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

  Future<void> test_Should_change_nothing_if_not_on_a_field() async {
    await assertNoFix(
      AddMissingFieldInEquatablePropsFix.new,
      code:
          '''
${nodeToFixStart}void main() {}$nodeToFixEnd
''',
    );
  }

  Future<void> test_Should_change_nothing_outside_a_class() async {
    await assertNoFix(
      AddMissingFieldInEquatablePropsFix.new,
      code:
          '''
const ${nodeToFixStart}name = 'Ada'$nodeToFixEnd;
''',
    );
  }

  void test_Should_tell_the_user_what_it_does() {
    final fix = AddMissingFieldInEquatablePropsFix(
      context: StubCorrectionProducerContext.instance,
    );

    expect(
      fix.fixKind.message,
      'Add the missing field inside the equatable props '
      'field or getter.',
    );
  }

  void test_Should_apply_to_a_single_location() {
    final fix = AddMissingFieldInEquatablePropsFix(
      context: StubCorrectionProducerContext.instance,
    );

    expect(fix.applicability, CorrectionApplicability.singleLocation);
  }
}

@reflectiveTest
class AddAllMissingFieldInEquatablePropsFixTest
    extends MissingFieldInEquatablePropsAnalysisRuleTest {
  Future<void> test_Should_add_every_missing_field_to_the_props() async {
    await assertFix(
      AddAllMissingFieldInEquatablePropsFix.new,
      code:
          '''
import 'package:equatable/equatable.dart';

class Person extends Equatable {
  const Person(this.name, this.age, this.city);

  final String name;

  final int ${nodeToFixStart}age$nodeToFixEnd;

  final String city;

  @override
  List<Object?> get props => [name];
}
''',
      fixedCode: '''
import 'package:equatable/equatable.dart';

class Person extends Equatable {
  const Person(this.name, this.age, this.city);

  final String name;

  final int age;

  final String city;

  @override
  List<Object?> get props => [name, age, city];
}
''',
    );
  }

  Future<void> test_Should_change_nothing_if_one_field_is_missing() async {
    await assertNoFix(
      AddAllMissingFieldInEquatablePropsFix.new,
      code:
          '''
import 'package:equatable/equatable.dart';

class Person extends Equatable {
  const Person(this.name);

  final String ${nodeToFixStart}name$nodeToFixEnd;

  @override
  List<Object?> get props => [];
}
''',
    );
  }

  Future<void> test_Should_change_nothing_if_not_on_a_field() async {
    await assertNoFix(
      AddAllMissingFieldInEquatablePropsFix.new,
      code:
          '''
${nodeToFixStart}void main() {}$nodeToFixEnd
''',
    );
  }

  Future<void> test_Should_change_nothing_outside_a_class() async {
    await assertNoFix(
      AddAllMissingFieldInEquatablePropsFix.new,
      code:
          '''
const ${nodeToFixStart}name = 'Ada'$nodeToFixEnd;
''',
    );
  }

  void test_Should_tell_the_user_what_it_does() {
    final fix = AddAllMissingFieldInEquatablePropsFix(
      context: StubCorrectionProducerContext.instance,
    );

    expect(
      fix.fixKind.message,
      'Add all the missing fields inside the equatable props '
      'field or getter.',
    );
  }

  void test_Should_apply_to_a_single_location() {
    final fix = AddAllMissingFieldInEquatablePropsFix(
      context: StubCorrectionProducerContext.instance,
    );

    expect(fix.applicability, CorrectionApplicability.singleLocation);
  }
}
