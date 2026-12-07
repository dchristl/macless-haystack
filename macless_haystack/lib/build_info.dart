const appVersion = String.fromEnvironment(
  'APP_VERSION',
  defaultValue: '3.0.0-DEV',
);

const appGitCommit = String.fromEnvironment(
  'APP_GIT_COMMIT',
  defaultValue: 'unknown',
);

const appGitBranch = String.fromEnvironment(
  'APP_GIT_BRANCH',
  defaultValue: 'unknown',
);

const appBuildInfo =
    'Version: $appVersion\nCommit: $appGitCommit\nBranch: $appGitBranch';
