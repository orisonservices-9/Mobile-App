const fs = require('fs');
const path = require('path');

const targetPath = 'C:\\myprojects\\Mobile-App\\lib\\core\\theme\\text_style_helper.dart';

const combos = [
  { size: 7, weights: ['ExtraBold', 'Black'] },
  { size: 7.5, weights: ['Regular', 'ExtraBold', 'Black'] },
  { size: 8, weights: ['Regular', 'Bold', 'ExtraBold', 'Black'] },
  { size: 8.5, weights: ['Regular', 'ExtraBold', 'Black'] },
  { size: 9, weights: ['Regular', 'Bold', 'ExtraBold', 'Black'] },
  { size: 9.5, weights: ['Regular', 'SemiBold', 'Bold', 'ExtraBold', 'Black'] },
  { size: 10, weights: ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold', 'Black'] },
  { size: 10.5, weights: ['Regular', 'SemiBold', 'Bold', 'ExtraBold', 'Black'], height: 1.35 },
  { size: 11, weights: ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold', 'Black'] },
  { size: 11.5, weights: ['Regular', 'SemiBold', 'Bold', 'ExtraBold', 'Black'] },
  { size: 12, weights: ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold', 'Black'] },
  { size: 12.5, weights: ['Regular', 'ExtraBold', 'Black'] },
  { size: 13, weights: ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold', 'Black'] },
  { size: 13.5, weights: ['Black'] },
  { size: 14, weights: ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold', 'Black'] },
  { size: 15, weights: ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold', 'Black'] },
  { size: 16, weights: ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold', 'Black'] },
  { size: 16.5, weights: ['Black'] },
  { size: 17, weights: ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold', 'Black'] },
  { size: 18, weights: ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold', 'Black'] },
  { size: 19, weights: ['Black'] },
  { size: 20, weights: ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold', 'Black'] },
  { size: 21, weights: ['ExtraBold', 'Black'] },
  { size: 22, weights: ['ExtraBold', 'Black'] },
  { size: 23, weights: ['ExtraBold', 'Black'] },
  { size: 24, weights: ['Bold', 'Black'] },
  { size: 25, weights: ['Black'] },
  { size: 27, weights: ['Black'] },
  { size: 28, weights: ['Bold', 'Black'] },
  { size: 30, weights: ['Black'] },
  { size: 32, weights: ['Black'] },
  { size: 34, weights: ['Black'] },
  { size: 36, weights: ['Black'] }
];

let getters = [];

combos.forEach(item => {
  const sizeNum = item.size;
  const sizeStr = item.size.toString().replace('.', '_');
  let category = 'body';
  if (sizeNum >= 32) category = 'display';
  else if (sizeNum >= 24) category = 'heading';
  else if (sizeNum >= 17) category = 'title';
  else category = 'body';

  const sizeToken = `AppFontSizes.size${sizeStr}`;

  item.weights.forEach(w => {
    const weightToken = `AppFontWeights.${w.charAt(0).toLowerCase() + w.slice(1)}`;
    const namePJS = `${category}${sizeStr}${w}PlusJakartaSans`;
    const nameInter = `${category}${sizeStr}${w}Inter`;
    const heightProp = item.height ? `\n        height: ${item.height},` : '';

    getters.push(`  TextStyle get ${namePJS} => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: ${sizeToken},
        fontWeight: ${weightToken},${heightProp}
      );
  TextStyle get ${nameInter} => ${namePJS};`);

    // Add category aliases
    if (category !== 'body') {
      getters.push(`  TextStyle get body${sizeStr}${w}PlusJakartaSans => ${namePJS};`);
      getters.push(`  TextStyle get body${sizeStr}${w}Inter => ${namePJS};`);
    }
    if (sizeNum <= 13) {
      getters.push(`  TextStyle get label${sizeStr}${w}PlusJakartaSans => ${namePJS};`);
      getters.push(`  TextStyle get label${sizeStr}${w}Inter => ${namePJS};`);
    }
    if (sizeNum >= 14 && sizeNum <= 16) {
      getters.push(`  TextStyle get title${sizeStr}${w}PlusJakartaSans => ${namePJS};`);
      getters.push(`  TextStyle get title${sizeStr}${w}Inter => ${namePJS};`);
    }
  });
});

// Public Sans getters
const publicSansList = [
  { size: 12, weight: 'Regular' },
  { size: 12, weight: 'Bold' },
  { size: 14, weight: 'Regular' },
  { size: 14, weight: 'Medium' },
  { size: 14, weight: 'SemiBold' },
  { size: 14, weight: 'Bold' },
  { size: 18, weight: 'Bold' },
];

let publicSansGetters = publicSansList.map(item => {
  const sizeStr = item.size.toString().replace('.', '_');
  const weightToken = `AppFontWeights.${item.weight.charAt(0).toLowerCase() + item.weight.slice(1)}`;
  const cat = item.size >= 17 ? 'title' : 'body';
  return `  TextStyle get ${cat}${sizeStr}${item.weight}PublicSans => TextStyle(
        fontFamily: FontHelper.publicSans,
        fontSize: AppFontSizes.size${sizeStr},
        fontWeight: ${weightToken},
      );`;
});

const content = `import 'package:flutter/material.dart';
import 'app_text_styles.dart';
import 'font_helper.dart';

/// Centralized Singleton TextStyleHelper.
/// Provides standardized typography getters using [FontHelper.current] (Plus Jakarta Sans).
///
/// Usage:
/// \`\`\`dart
/// TextStyleHelper.instance.body14RegularPlusJakartaSans
/// TextStyleHelper.instance.title18BoldPlusJakartaSans
/// TextStyleHelper.instance.body14RegularPlusJakartaSans.copyWith(color: AppColors.primary)
/// \`\`\`
class TextStyleHelper {
  static final TextStyleHelper _instance = TextStyleHelper._internal();

  factory TextStyleHelper() => _instance;

  TextStyleHelper._internal();

  static TextStyleHelper get instance => _instance;

  // ===========================================================================
  // PLUS JAKARTA SANS TYPOGRAPHY GETTERS (DRIVEN BY FontHelper.current)
  // WITH BACKWARDS-COMPATIBLE ALIASES
  // ===========================================================================

${getters.join('\n\n')}

  // ===========================================================================
  // PUBLIC SANS TYPOGRAPHY GETTERS (PRESERVED)
  // ===========================================================================

${publicSansGetters.join('\n\n')}
}
`;

fs.writeFileSync(targetPath, content);
console.log('Generated complete TextStyleHelper with Plus Jakarta Sans and backwards-compatible aliases!');
