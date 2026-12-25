import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/source/source_range.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_dart.dart';

/// Removes the `const` keyword of [list], if it has one.
///
/// A list needs it before receiving an element that is not a constant, such as
/// a field.
void removeConstFromList(DartFileEditBuilder fileBuilder, ListLiteral list) {
  final constKeyword = list.constKeyword;
  if (constKeyword == null) {
    return;
  }

  final listStart = list.typeArguments?.offset ?? list.leftBracket.offset;
  fileBuilder.addDeletion(
    SourceRange(constKeyword.offset, listStart - constKeyword.offset),
  );
}
