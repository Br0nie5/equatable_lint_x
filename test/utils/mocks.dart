import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:analyzer_testing/correction/assist_processor.dart';
import 'package:analyzer_testing/package_config_file_builder.dart';

const _equatableLibraryPath = 'lib/equatable.dart';

const _equatableLibraryContent = '''
@immutable
abstract mixin class Equatable {
  const Equatable();

  List<Object?> get props;
}
''';

extension Mocks on AnalysisRuleTest {
  void setEquatablePackageMock() {
    final package = newPackage('equatable');
    package.addFile(_equatableLibraryPath, _equatableLibraryContent);
  }
}

extension AssistMocks on AssistProcessorTest {
  /// Makes a mock of the equatable package available to the tested code.
  ///
  /// Must be called after `super.setUp()`, which writes a package
  /// configuration without it.
  void setEquatablePackageMock() {
    final packageRootPath = '$packagesRootPath/equatable';
    newFile(
      '$packageRootPath/$_equatableLibraryPath',
      _equatableLibraryContent,
    );
    writeTestPackageConfig2(
      config: PackageConfigFileBuilder()
        ..add(name: 'equatable', rootFolder: getFolder(packageRootPath)),
    );
  }
}
