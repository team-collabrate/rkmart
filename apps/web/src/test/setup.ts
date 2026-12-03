import '@testing-library/jest-dom/vitest'
import { cleanup } from '@testing-library/react'
import { afterEach } from 'vitest'

// The app opens in Tamil. Most tests read English text, so they start in English; the tests that
// check the Tamil default clear this key first (see i18n.test.ts).
try {
  localStorage.setItem('rk.lang', 'en')
} catch {
  // Node-only test files have no localStorage.
}

afterEach(() => {
  cleanup()
})
