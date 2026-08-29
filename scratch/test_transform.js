function getGetterName(size, weightStr) {
  let sizeNum = parseFloat(size);
  let sizeStr = size.toString().replace('.', '_');
  let category = 'body';
  if (sizeNum >= 32) category = 'display';
  else if (sizeNum >= 24) category = 'heading';
  else if (sizeNum >= 17) category = 'title';
  else category = 'body';

  let w = 'Regular';
  if (weightStr.includes('900') || weightStr.includes('black')) w = 'Black';
  else if (weightStr.includes('800') || weightStr.includes('extraBold')) w = 'ExtraBold';
  else if (weightStr.includes('700') || weightStr.includes('bold')) w = 'Bold';
  else if (weightStr.includes('600') || weightStr.includes('semiBold')) w = 'SemiBold';
  else if (weightStr.includes('500') || weightStr.includes('medium')) w = 'Medium';
  else w = 'Regular';

  return `${category}${sizeStr}${w}Inter`;
}

console.log(getGetterName(14, 'w700')); // body14BoldInter
console.log(getGetterName(10.5, 'w400')); // body10_5RegularInter
console.log(getGetterName(17, 'w900')); // title17BlackInter
console.log(getGetterName(24, 'w900')); // heading24BlackInter
console.log(getGetterName(32, 'w900')); // display32BlackInter
console.log(getGetterName(8.5, 'black')); // body8_5BlackInter
