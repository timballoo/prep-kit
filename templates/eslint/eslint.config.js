import js from '@eslint/js';
import globals from 'globals';
import noUnsanitized from 'eslint-plugin-no-unsanitized';
import security from 'eslint-plugin-security';

export default [
  {
    ignores: [
      '**/node_modules/**',
      '**/vendor/**',
      '**/assets/vendors/**',
      '**/*.min.js',
      '**/*.bundle.js',
      '**/dist/**',
      '**/build/**',
      '**/coverage/**',
      '**/playwright-report/**',
      '**/test-results/**',
    ],
  },
  js.configs.recommended,
  {
    files: ['**/*.js'],
    languageOptions: {
      ecmaVersion: 'latest',
      sourceType: 'script',
      globals: {
        ...globals.browser,
        ...globals.node,
        console: 'readonly',
        $: 'readonly',
        jQuery: 'readonly',
        // Third-party browser globals loaded via script tags
        DOMPurify: 'readonly',
        plausible: 'readonly',
        cytoscape: 'readonly',
        echarts: 'readonly',
        PptxGenJS: 'readonly',
        Tabulator: 'readonly',
        Gantt: 'readonly',
      },
    },
    plugins: {
      security,
      'no-unsanitized': noUnsanitized,
    },
    rules: {
      ...security.configs.recommended.rules,
      // Not useful for browser UI code; overwhelmingly noisy on legacy files.
      'security/detect-object-injection': 'off',
      'security/detect-non-literal-fs-filename': 'off',
      'security/detect-unsafe-regex': 'warn',
      'security/detect-non-literal-regexp': 'warn',
      'no-unsanitized/property': 'error',
      'no-unsanitized/method': 'error',
      // Warnings keep legacy files committable while still surfacing them.
      'no-unused-vars': ['warn', { args: 'none', varsIgnorePattern: '^_' }],
      // Stylistic ES2022 rule; not useful for this codebase and noisy on rethrows.
      'preserve-caught-error': 'off',
    },
  },
  {
    // Example override for a folder of ES modules (repos copy and tailor this).
    files: ['**/js/modules/**/*.js'],
    languageOptions: {
      sourceType: 'module',
    },
  },
];
