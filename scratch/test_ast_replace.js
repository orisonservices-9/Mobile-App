function parseAndReplaceTextStyles(code) {
  let result = '';
  let i = 0;
  while (i < code.length) {
    // Check for const TextStyle or TextStyle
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
      // Find matching closing parenthesis
      let depth = 1;
      let j = i + matchLen;
      while (j < code.length && depth > 0) {
        if (code[j] === '(') depth++;
        else if (code[j] === ')') depth--;
        j++;
      }

      const argsStr = code.slice(i + matchLen, j - 1).trim();

      // Parse args
      let fontSize = null;
      let fontWeight = 'w400';
      let otherProps = [];

      // Split args by top-level commas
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
          // handled by FontHelper.current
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

const sample = `
class Test {
  final s1 = const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.black);
  final s2 = TextStyle(fontSize: 10.5, color: _muted);
  final s3 = const TextStyle(fontSize: 17, fontWeight: FontWeight.w900);
}
`;

console.log(parseAndReplaceTextStyles(sample));
