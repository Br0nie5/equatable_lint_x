import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

/// Returns the first list written in [propsNode], the equatable props getter or
/// field.
///
/// Returns null if [propsNode] is neither of them, or if its value is not
/// written as a list (`props => List.empty()`).
ListLiteral? getEquatablePropsList(AstNode propsNode) {
  final propsValue = switch (propsNode) {
    MethodDeclaration(:final body) => body,
    FieldDeclaration(:final fields) => fields,
    _ => null,
  };

  final visitor = _FirstListVisitor();
  propsValue?.accept(visitor);

  return visitor.firstList;
}

class _FirstListVisitor extends RecursiveAstVisitor<void> {
  ListLiteral? firstList;

  @override
  void visitListLiteral(ListLiteral node) {
    firstList ??= node;
  }
}
