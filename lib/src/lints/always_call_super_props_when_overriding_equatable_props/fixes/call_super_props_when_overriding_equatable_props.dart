import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analysis_server_plugin/edit/dart/dart_fix_kind_priority.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:equatable_lint_x/src/constants/equatable_constants.dart';
import 'package:equatable_lint_x/src/lints/always_call_super_props_when_overriding_equatable_props/always_call_super_props_when_overriding_equatable_props.dart';
import 'package:equatable_lint_x/src/utils/get_equatable_props_list.dart';
import 'package:equatable_lint_x/src/utils/remove_const_from_list.dart';

/// Fix resolver for lint [AlwaysCallSuperPropsWhenOverridingEquatableProps].
/// Call super.props in the equatable props field or getter.
class CallSuperPropsWhenOverridingEquatableProps
    extends ResolvedCorrectionProducer {
  /// [CallSuperPropsWhenOverridingEquatableProps] constructor.
  CallSuperPropsWhenOverridingEquatableProps({required super.context});

  /// [FixKind] defined for [CallSuperPropsWhenOverridingEquatableProps.fixKind]
  static final fix = FixKind(
    AlwaysCallSuperPropsWhenOverridingEquatableProps.code.lowerCaseName,
    DartFixKindPriority.standard,
    '''Call super.${EquatableConst.propsFieldName} in the ${EquatableConst.packageName} ${EquatableConst.propsFieldName} field or getter.''',
  );

  @override
  FixKind get fixKind => fix;

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final propsList = getEquatablePropsList(node);
    if (propsList == null) {
      return;
    }

    await builder.addDartFileEdit(file, (fileBuilder) {
      const superPropsCall = '...super.${EquatableConst.propsFieldName}';

      removeConstFromList(fileBuilder, propsList);
      fileBuilder.addSimpleInsertion(
        propsList.leftBracket.end,
        propsList.elements.isEmpty ? superPropsCall : '$superPropsCall, ',
      );
    });
  }
}
