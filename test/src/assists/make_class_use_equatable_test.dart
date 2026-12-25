import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer_plugin/utilities/assist/assist.dart';
import 'package:analyzer_testing/correction/assist_processor.dart';
import 'package:equatable_lint_x/src/assists/make_class_use_equatable.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../utils/mocks.dart';
import '../../utils/user_cursor.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(MakeClassExtendEquatableTest);
    defineReflectiveTests(MakeClassWithEquatableTest);
  });
}

@reflectiveTest
class MakeClassExtendEquatableTest extends AssistProcessorTest {
  @override
  AssistKind get kind => const AssistKind(
    'make_class_extends_equatable',
    50,
    'Make class extends Equatable',
  );

  @override
  void setUp() {
    super.setUp();
    setEquatablePackageMock();
    registerAssist(MakeClassExtendEquatable.new);
  }

  Future<void> test_Should_make_the_class_extend_Equatable() async {
    await resolveTestCode('''
class ${userCursor}Person {
  const Person(this.name, this.age);

  final String name;

  final int age;
}
''');
    await assertHasAssist('''
import 'package:equatable/equatable.dart';

class Person extends Equatable {
  const Person(this.name, this.age);

  final String name;

  final int age;

  @override
  List<Object?> get props => [name, age];
}
''');
  }

  Future<void> test_Should_add_the_import_after_the_others() async {
    await resolveTestCode('''
import 'dart:async';
import 'dart:convert';

class ${userCursor}Person {}
''');
    await assertHasAssist('''
import 'dart:async';
import 'dart:convert';
import 'package:equatable/equatable.dart';

class Person extends Equatable {
  @override
  List<Object?> get props => [];
}
''');
  }

  Future<void> test_Should_not_import_equatable_twice() async {
    await resolveTestCode('''
import 'package:equatable/equatable.dart';

class ${userCursor}Person {}
''');
    await assertHasAssist('''
import 'package:equatable/equatable.dart';

class Person extends Equatable {
  @override
  List<Object?> get props => [];
}
''');
  }

  Future<void> test_Should_not_be_offered_to_an_Equatable_class() async {
    await resolveTestCode('''
import 'package:equatable/equatable.dart';

class ${userCursor}Person extends Equatable {
  @override
  List<Object?> get props => [];
}
''');
    await assertNoAssist();
  }

  Future<void> test_Should_not_be_offered_if_class_has_a_parent() async {
    await resolveTestCode('''
class Person {}

class ${userCursor}Employee extends Person {}
''');
    await assertNoAssist();
  }

  Future<void> test_Should_not_be_offered_outside_a_class() async {
    await resolveTestCode('''
void ${userCursor}main() {}
''');
    await assertNoAssist();
  }

  void test_Should_apply_to_a_single_location() {
    final assist = MakeClassExtendEquatable(
      context: StubCorrectionProducerContext.instance,
    );

    expect(assist.applicability, CorrectionApplicability.singleLocation);
  }
}

@reflectiveTest
class MakeClassWithEquatableTest extends AssistProcessorTest {
  @override
  AssistKind get kind => const AssistKind(
    'make_class_with_equatable_mixin',
    50,
    'Make class with Equatable mixin',
  );

  @override
  void setUp() {
    super.setUp();
    setEquatablePackageMock();
    registerAssist(MakeClassWithEquatable.new);
  }

  Future<void> test_Should_add_the_Equatable_mixin() async {
    await resolveTestCode('''
class ${userCursor}Person {
  const Person(this.name, this.age);

  final String name;

  final int age;
}
''');
    await assertHasAssist('''
import 'package:equatable/equatable.dart';

class Person with Equatable {
  const Person(this.name, this.age);

  final String name;

  final int age;

  @override
  List<Object?> get props => [name, age];
}
''');
  }

  Future<void> test_Should_add_the_mixin_after_the_parent() async {
    await resolveTestCode('''
class Person {}

class ${userCursor}Employee extends Person {}
''');
    await assertHasAssist('''
import 'package:equatable/equatable.dart';

class Person {}

class Employee extends Person with Equatable {
  @override
  List<Object?> get props => [];
}
''');
  }

  Future<void> test_Should_add_the_mixin_after_the_others() async {
    await resolveTestCode('''
mixin Named {}

class ${userCursor}Person with Named {}
''');
    await assertHasAssist('''
import 'package:equatable/equatable.dart';

mixin Named {}

class Person with Named, Equatable {
  @override
  List<Object?> get props => [];
}
''');
  }

  Future<void> test_Should_not_be_offered_to_an_Equatable_class() async {
    await resolveTestCode('''
import 'package:equatable/equatable.dart';

class ${userCursor}Person with Equatable {
  @override
  List<Object?> get props => [];
}
''');
    await assertNoAssist();
  }

  Future<void> test_Should_not_be_offered_outside_a_class() async {
    await resolveTestCode('''
void ${userCursor}main() {}
''');
    await assertNoAssist();
  }

  void test_Should_apply_to_a_single_location() {
    final assist = MakeClassWithEquatable(
      context: StubCorrectionProducerContext.instance,
    );

    expect(assist.applicability, CorrectionApplicability.singleLocation);
  }
}
