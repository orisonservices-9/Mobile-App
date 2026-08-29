const fs = require('fs');
const path = require('path');

const root = 'C:\\myprojects\\Mobile-App';

function walk(dir) {
  let results = [];
  const list = fs.readdirSync(dir);
  list.forEach(file => {
    file = path.join(dir, file);
    const stat = fs.statSync(file);
    if (stat && stat.isDirectory()) results = results.concat(walk(file));
    else if (file.endsWith('.dart')) results.push(file);
  });
  return results;
}

function parseAndReplaceTextStyles(code) {
  let result = '';
  let i = 0;
  while (i < code.length) {
    if (i >= 3 && code.slice(i - 3, i) === 'pw.') {
      result += code[i];
      i++;
      continue;
    }

    let isConst = false;
    let matchIndex = -1;
    let matchLen = 0;

    const constMatch = code.slice(i).match(/^const\s+TextStyle\s*\(/);
    const normalMatch = code.slice(i).match(/^TextStyle\s*\(/);

    if (constMatch) {
      isConst = true;
      matchIndex = i;
      matchLen = constMatch[0].length;
    } else if (normalMatch) {
      isConst = false;
      matchIndex = i;
      matchLen = normalMatch[0].length;
    }

    if (matchIndex !== -1) {
      let depth = 1;
      let j = i + matchLen;
      while (j < code.length && depth > 0) {
        if (code[j] === '(') depth++;
        else if (code[j] === ')') depth--;
        j++;
      }

      const argsStr = code.slice(i + matchLen, j - 1).trim();

      let fontSize = null;
      let fontWeight = 'w400';
      let otherProps = [];

      let currentArg = '';
      let argDepth = 0;
      for (let k = 0; k < argsStr.length; k++) {
        const c = argsStr[k];
        if (c === '(' || c === '{' || c === '[') argDepth++;
        else if (c === ')' || c === '}' || c === ']') argDepth--;

        if (c === ',' && argDepth === 0) {
          if (currentArg.trim()) processArg(currentArg.trim());
          currentArg = '';
        } else {
          currentArg += c;
        }
      }
      if (currentArg.trim()) processArg(currentArg.trim());

      function processArg(arg) {
        const sm = arg.match(/^fontSize:\s*([0-9]+(?:\.[0-9]+)?)/);
        if (sm) {
          fontSize = parseFloat(sm[1]);
          return;
        }
        const wm = arg.match(/^fontWeight:\s*(?:FontWeight\.|AppFontWeights\.)(w[0-9]+|bold|normal|regular|medium|semiBold|extraBold|black)/);
        if (wm) {
          const wStr = wm[1];
          if (wStr === 'normal' || wStr === 'regular') fontWeight = 'w400';
          else if (wStr === 'medium') fontWeight = 'w500';
          else if (wStr === 'semiBold') fontWeight = 'w600';
          else if (wStr === 'bold') fontWeight = 'w700';
          else if (wStr === 'extraBold') fontWeight = 'w800';
          else if (wStr === 'black') fontWeight = 'w900';
          else fontWeight = wStr;
          return;
        }
        if (arg.startsWith('fontFamily:')) {
          return;
        }
        otherProps.push(arg);
      }

      if (fontSize !== null) {
        const sizeStr = fontSize.toString().replace('.', '_');
        let category = 'body';
        if (fontSize >= 32) category = 'display';
        else if (fontSize >= 24) category = 'heading';
        else if (fontSize >= 17) category = 'title';
        else category = 'body';

        let w = 'Regular';
        if (fontWeight === 'w900') w = 'Black';
        else if (fontWeight === 'w800') w = 'ExtraBold';
        else if (fontWeight === 'w700') w = 'Bold';
        else if (fontWeight === 'w600') w = 'SemiBold';
        else if (fontWeight === 'w500') w = 'Medium';
        else w = 'Regular';

        const getter = `${category}${sizeStr}${w}Inter`;
        let replacement = `TextStyleHelper.instance.${getter}`;
        if (otherProps.length > 0) {
          replacement += `.copyWith(${otherProps.join(', ')})`;
        }

        result += replacement;
        i = j;
        continue;
      }
    }

    result += code[i];
    i++;
  }
  return result;
}

const files = walk(path.join(root, 'lib')).filter(f => {
  return !f.includes('core\\theme') && !f.includes('core/theme');
});

let modifiedFiles = 0;

files.forEach(f => {
  let content = fs.readFileSync(f, 'utf8');
  if (!content.includes('TextStyle(')) return;

  let newContent = parseAndReplaceTextStyles(content);

  // Ensure theme import exists if TextStyleHelper was introduced
  if (newContent.includes('TextStyleHelper.instance') && !newContent.includes('package:orison_parent_app/core/theme/theme.dart')) {
    newContent = "import 'package:orison_parent_app/core/theme/theme.dart';\n" + newContent;
  }

  // Remove const from container widgets that now contain runtime TextStyleHelper expressions
  newContent = newContent.replace(/const\s+Text\s*\(/g, 'Text(');
  newContent = newContent.replace(/const\s+Text\.rich\s*\(/g, 'Text.rich(');
  newContent = newContent.replace(/const\s+Row\s*\(/g, 'Row(');
  newContent = newContent.replace(/const\s+Column\s*\(/g, 'Column(');
  newContent = newContent.replace(/const\s+Expanded\s*\(/g, 'Expanded(');
  newContent = newContent.replace(/const\s+Padding\s*\(/g, 'Padding(');
  newContent = newContent.replace(/const\s+Container\s*\(/g, 'Container(');
  newContent = newContent.replace(/const\s+Card\s*\(/g, 'Card(');
  newContent = newContent.replace(/const\s+Center\s*\(/g, 'Center(');
  newContent = newContent.replace(/const\s+Align\s*\(/g, 'Align(');
  newContent = newContent.replace(/const\s+ListTile\s*\(/g, 'ListTile(');
  newContent = newContent.replace(/const\s+InkWell\s*\(/g, 'InkWell(');
  newContent = newContent.replace(/const\s+Wrap\s*\(/g, 'Wrap(');
  newContent = newContent.replace(/const\s+SizedBox\s*\(\s*child\s*:/g, 'SizedBox(child:');
  newContent = newContent.replace(/const\s+DecoratedBox\s*\(/g, 'DecoratedBox(');
  newContent = newContent.replace(/const\s+Positioned\s*\(/g, 'Positioned(');
  newContent = newContent.replace(/const\s+Flexible\s*\(/g, 'Flexible(');
  newContent = newContent.replace(/const\s+ButtonStyle\s*\(/g, 'ButtonStyle(');
  newContent = newContent.replace(/const\s+WidgetStatePropertyAll\s*\(/g, 'WidgetStatePropertyAll(');

  if (newContent !== content) {
    fs.writeFileSync(f, newContent);
    modifiedFiles++;
  }
});

console.log('Successfully migrated', modifiedFiles, 'files across all modules to TextStyleHelper.instance!');
