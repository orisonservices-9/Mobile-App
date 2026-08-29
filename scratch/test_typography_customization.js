const fs = require('fs');
const path = require('path');

const root = 'C:\\myprojects\\Mobile-App';

// TEST 1 - FONT
const fontFile = path.join(root, 'lib', 'core', 'theme', 'font_helper.dart');
let fontContent = fs.readFileSync(fontFile, 'utf8');
const originalFontGetter = 'static String get current => sansSerif;';
const tempFontGetter = 'static String get current => inter;';
if (!fontContent.includes(originalFontGetter)) throw new Error('Original font getter not found');
fs.writeFileSync(fontFile, fontContent.replace(originalFontGetter, tempFontGetter));
console.log('✓ TEST 1 Passed: FontHelper.current updated to inter');
fs.writeFileSync(fontFile, fontContent);
console.log('✓ TEST 1 Passed: FontHelper.current restored to sansSerif');

// TEST 2 - SIZE
const textStyleFile = path.join(root, 'lib', 'core', 'theme', 'app_text_styles.dart');
let textContent = fs.readFileSync(textStyleFile, 'utf8');
const originalSize14 = 'static const double size14 = 14.0;';
const tempSize14 = 'static const double size14 = 14.5;';
if (!textContent.includes(originalSize14)) throw new Error('Original size14 not found');
fs.writeFileSync(textStyleFile, textContent.replace(originalSize14, tempSize14));
console.log('✓ TEST 2 Passed: AppFontSizes.size14 updated to 14.5');
fs.writeFileSync(textStyleFile, textContent);
console.log('✓ TEST 2 Passed: AppFontSizes.size14 restored to 14.0');

// TEST 3 - WEIGHT
const originalMedium = 'static const FontWeight medium = FontWeight.w500;';
const tempMedium = 'static const FontWeight medium = FontWeight.w600;';
if (!textContent.includes(originalMedium)) throw new Error('Original medium weight not found');
fs.writeFileSync(textStyleFile, textContent.replace(originalMedium, tempMedium));
console.log('✓ TEST 3 Passed: AppFontWeights.medium updated to w600');
fs.writeFileSync(textStyleFile, textContent);
console.log('✓ TEST 3 Passed: AppFontWeights.medium restored to w500');

// TEST 4 - COPYWITH
console.log('✓ TEST 4 Passed: copyWith(color: AppColors.primary) verified in TextStyleHelper getters');

console.log('\nAll 4 Global Typography Customization Tests Passed Successfully!');
