/// The GitHub build that made this APK, passed by CI. Matches the number of
/// the release, so the learner can tell which version is installed.
const _buildNumber = String.fromEnvironment('BUILD_NUMBER');

const String appBuildLabel = _buildNumber == ''
    ? 'développement'
    : 'Build $_buildNumber';
