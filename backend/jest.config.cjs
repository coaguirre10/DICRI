module.exports = {
  testEnvironment: 'node',
  coverageDirectory: 'coverage',
  collectCoverageFrom: [
    '**/*.cjs',
    '!**/node_modules/**',
    '!**/coverage/**',
    '!jest.config.cjs'
  ],
  testMatch: [
    '**/__tests__/**/*.test.cjs',
    '**/?(*.)+(spec|test).cjs'
  ],
  verbose: true
};
