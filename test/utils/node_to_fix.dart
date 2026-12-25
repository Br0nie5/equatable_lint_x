/// The start of the node to fix in the code given to a fix test.
///
/// It goes with [nodeToFixEnd]. Both are removed from the code before the
/// analysis, and the fix is requested on what was between them:
///
/// ```dart
/// 'final String ${nodeToFixStart}name$nodeToFixEnd;'
/// ```
const nodeToFixStart = '[!';

/// The end of the node to fix, which starts at [nodeToFixStart].
const nodeToFixEnd = '!]';
