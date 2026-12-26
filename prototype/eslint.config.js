import js from '@eslint/js';
import globals from 'globals';

export default [
  { ignores: ['dist/**', 'reports/**', 'playwright-report/**', 'test-results/**'] },
  js.configs.recommended,
  {
    files: ['src/**/*.js', 'config/**/*.js', 'service-worker.js', 'sw.js'],
    languageOptions: { globals: { ...globals.browser, ...globals.serviceworker } },
    rules: {
      'no-eval': 'error',
      'no-implied-eval': 'error',
      'no-new-func': 'error',
      'no-script-url': 'error',
    },
  },
  {
    files: ['eslint.config.js', 'scripts/**/*.mjs', 'tests/**/*.{js,mjs}'],
    languageOptions: { globals: { ...globals.node, ...globals.browser } },
  },
  {
    files: ['src/model/**/*.js', 'config/**/*.js'],
    rules: {
      'no-restricted-imports': [
        'error',
        { patterns: ['**/view/**', '**/controller/**', '**/infrastructure/**'] },
      ],
    },
  },
  {
    files: ['src/view/**/*.js'],
    rules: {
      'no-restricted-imports': [
        'error',
        { patterns: ['**/controller/**', '**/infrastructure/**'] },
      ],
    },
  },
];
