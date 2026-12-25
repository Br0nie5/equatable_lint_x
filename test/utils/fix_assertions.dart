import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/src/test_utilities/test_code_format.dart';
import 'package:analyzer_plugin/protocol/protocol_common.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:test/test.dart';

import 'node_to_fix.dart';

/// Assertions on the fixes of the tested rule.
///
/// The code given to them marks the node to fix with [nodeToFixStart] and
/// [nodeToFixEnd]:
///
/// ```dart
/// await assertNoFix(
///   AddMissingFieldInEquatablePropsFix.new,
///   code: "const ${nodeToFixStart}name = 'Ada'$nodeToFixEnd;",
/// );
/// ```
extension FixAssertions on AnalysisRuleTest {
  /// Asserts that the fix built by [createFix] turns [code] into [fixedCode].
  ///
  /// Fails if the tested rule does not report the marked node, since the fix
  /// would never be offered there.
  Future<void> assertFix(
    ResolvedCorrectionProducer Function({
      required CorrectionProducerContext context,
    })
    createFix, {
    required String code,
    required String fixedCode,
  }) async {
    final testCode = TestCode.parse(code);
    final edits = await _computeFixEdits(createFix, testCode);

    final markedRange = testCode.range.sourceRange;
    expect(
      result.diagnostics.where(
        (diagnostic) =>
            rule.diagnosticCodes.contains(diagnostic.diagnosticCode) &&
            diagnostic.offset == markedRange.offset &&
            diagnostic.length == markedRange.length,
      ),
      isNotEmpty,
      reason: 'The rule ${rule.name} does not report the marked node.',
    );
    expect(SourceEdit.applySequence(testCode.code, edits), fixedCode);
  }

  /// Asserts that the fix built by [createFix] changes nothing in [code].
  Future<void> assertNoFix(
    ResolvedCorrectionProducer Function({
      required CorrectionProducerContext context,
    })
    createFix, {
    required String code,
  }) async {
    expect(await _computeFixEdits(createFix, TestCode.parse(code)), isEmpty);
  }

  Future<List<SourceEdit>> _computeFixEdits(
    ResolvedCorrectionProducer Function({
      required CorrectionProducerContext context,
    })
    createFix,
    TestCode testCode,
  ) async {
    newFile(testFile.path, testCode.code);
    result = await resolveFile(testFile.path);
    final libraryResult = await result.session.getResolvedLibrary(result.path);

    final markedRange = testCode.range.sourceRange;
    final fix = createFix(
      context: CorrectionProducerContext.createResolved(
        libraryResult: libraryResult as ResolvedLibraryResult,
        unitResult: result,
        selectionOffset: markedRange.offset,
        selectionLength: markedRange.length,
      ),
    );
    final builder = ChangeBuilder(session: result.session);
    await fix.compute(builder);

    return builder.sourceChange.edits
        .expand((fileEdit) => fileEdit.edits)
        .toList();
  }
}
