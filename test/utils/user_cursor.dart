/// The position of the user's cursor in the code given to an assist test.
///
/// It is removed from the code before the analysis, and the assist is requested
/// where it was:
///
/// ```dart
/// await resolveTestCode('class ${userCursor}Person {}');
/// ```
const userCursor = '^';
