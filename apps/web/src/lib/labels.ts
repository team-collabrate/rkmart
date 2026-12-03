// Tamil names for the fixed product categories and units, so a Tamil screen does not mix in English.
// Anything not listed here (a category or unit the admin adds later) is shown as typed.

type Language = 'en' | 'ta'

const CATEGORY_TA: Record<string, string> = {
  'Dals and pulses': 'பருப்பு வகைகள்',
  'Spices and masala': 'மசாலா பொருட்கள்',
  'Rice and flour': 'அரிசி, மாவு',
  'Oil and ghee': 'எண்ணெய், நெய்',
  'Sugar and sweets': 'சர்க்கரை, இனிப்பு',
  'Snacks and others': 'தின்பண்டம், மற்றவை',
  'Dry fruits': 'உலர் பழங்கள்',
}

const UNIT_TA: Record<string, string> = {
  kg: 'கிலோ',
  g: 'கிராம்',
  litre: 'லிட்டர்',
  l: 'லிட்டர்',
  bag: 'மூட்டை',
  dozen: 'டஜன்',
  piece: 'எண்',
  pcs: 'எண்',
  packet: 'பாக்கெட்',
  tin: 'டின்',
  box: 'பெட்டி',
}

export function categoryName(category: string, language: Language): string {
  return language === 'ta' ? (CATEGORY_TA[category] ?? category) : category
}

export function unitName(unit: string, language: Language): string {
  return language === 'ta' ? (UNIT_TA[unit.trim().toLowerCase()] ?? unit) : unit
}
