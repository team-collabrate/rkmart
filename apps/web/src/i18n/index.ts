import i18n from 'i18next'
import { initReactI18next } from 'react-i18next'
import adminEn from './admin.en.json'
import adminTa from './admin.ta.json'
import deliveryEn from './delivery.en.json'
import deliveryTa from './delivery.ta.json'
import shopEn from './shop.en.json'
import shopTa from './shop.ta.json'
import en from './en.json'
import ta from './ta.json'

export type Language = 'en' | 'ta'
const STORAGE_KEY = 'rk.lang'

/** Tamil first: it is what opens on a new phone, and what a signed-in user gets until they choose. */
export const DEFAULT_LANGUAGE: Language = 'ta'

function readStoredLanguage(): Language {
  try {
    const value = localStorage.getItem(STORAGE_KEY)
    return value === 'en' ? 'en' : DEFAULT_LANGUAGE
  } catch {
    return DEFAULT_LANGUAGE
  }
}

export function setLanguage(lang: Language) {
  try {
    localStorage.setItem(STORAGE_KEY, lang)
  } catch {
    // Storage can be blocked; the switch still works for this session.
  }
  document.documentElement.lang = lang
  void i18n.changeLanguage(lang)
}

const initial = readStoredLanguage()
document.documentElement.lang = initial

void i18n.use(initReactI18next).init({
  resources: {
    en: { translation: { ...en, admin: adminEn, shop: shopEn, delivery: deliveryEn } },
    ta: { translation: { ...ta, admin: adminTa, shop: shopTa, delivery: deliveryTa } },
  },
  lng: initial,
  fallbackLng: 'en',
  interpolation: { escapeValue: false },
})

export default i18n
