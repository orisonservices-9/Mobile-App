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

        const getter = `${category}${sizeStr}${w}PlusJakartaSans`;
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

function cleanCode(code) {
  let cleaned = code
    .replace(/\.\.\/models\/models\.dart/g, 'package:orison_parent_app/parent/core/models/parent_models.dart')
    .replace(/\.\.\/models\/teacher_models\.dart/g, 'package:orison_parent_app/teacher/core/models/teacher_models.dart')
    .replace(/\.\.\/models\/leadership_models\.dart/g, 'package:orison_parent_app/leadership/core/models/leadership_models.dart')
    .replace(/\.\.\/models\/app_session\.dart/g, 'package:orison_parent_app/shared/auth/models/app_session.dart')
    .replace(/\.\.\/state\/parent_bloc\.dart/g, 'package:orison_parent_app/parent/core/bloc/parent_bloc.dart')
    .replace(/\.\.\/state\/teacher_bloc\.dart/g, 'package:orison_parent_app/teacher/core/bloc/teacher_bloc.dart')
    .replace(/\.\.\/state\/leadership_bloc\.dart/g, 'package:orison_parent_app/leadership/core/bloc/leadership_bloc.dart')
    .replace(/\.\.\/state\/auth_bloc\.dart/g, 'package:orison_parent_app/shared/auth/bloc/auth_bloc.dart')
    .replace(/\.\.\/school_brand\.dart/g, 'package:orison_parent_app/core/utils/brand_config.dart')
    .replace(/\.\.\/theme\.dart/g, 'package:orison_parent_app/core/theme/theme.dart')
    .replace(/package:orison_parent_app\/shared\/theme\/app_colors\.dart/g, 'package:orison_parent_app/core/theme/theme.dart')
    .replace(/package:orison_parent_app\/core\/theme\/app_colors\.dart/g, 'package:orison_parent_app/core/theme/theme.dart')
    .replace(/package:orison_parent_app\/shared\/theme\/app_theme\.dart/g, 'package:orison_parent_app/core/theme/theme.dart')
    .replace(/package:orison_parent_app\/core\/theme\/app_theme\.dart/g, 'package:orison_parent_app/core/theme/theme.dart')
    .replace(/parent_pages\.dart/g, 'package:orison_parent_app/parent/parent_all_pages.dart')
    .replace(/teacher_workflow_pages\.dart/g, 'package:orison_parent_app/teacher/teacher_all_pages.dart')
    .replace(/DropdownButtonFormField<String>\(\s+initialValue:/g, 'DropdownButtonFormField<String>(\n                value:')
    .replace(/_noticeCategoryStyle\b/g, 'noticeCategoryStyle')
    .replace(/_noticeTimeLabel\b/g, 'noticeTimeLabel')
    .replace(/_LeaveAttachmentField\b/g, 'LeaveAttachmentField')
    .replace(/_NoticeDetailPage\b/g, 'NoticeDetailPage');

  cleaned = parseAndReplaceTextStyles(cleaned);

  // Strip const from containers
  cleaned = cleaned.replace(/const\s+Text\s*\(/g, 'Text(');
  cleaned = cleaned.replace(/const\s+Text\.rich\s*\(/g, 'Text.rich(');
  cleaned = cleaned.replace(/const\s+Row\s*\(/g, 'Row(');
  cleaned = cleaned.replace(/const\s+Column\s*\(/g, 'Column(');
  cleaned = cleaned.replace(/const\s+Expanded\s*\(/g, 'Expanded(');
  cleaned = cleaned.replace(/const\s+Padding\s*\(/g, 'Padding(');
  cleaned = cleaned.replace(/const\s+Container\s*\(/g, 'Container(');
  cleaned = cleaned.replace(/const\s+Card\s*\(/g, 'Card(');
  cleaned = cleaned.replace(/const\s+Center\s*\(/g, 'Center(');
  cleaned = cleaned.replace(/const\s+Align\s*\(/g, 'Align(');
  cleaned = cleaned.replace(/const\s+ListTile\s*\(/g, 'ListTile(');
  cleaned = cleaned.replace(/const\s+InkWell\s*\(/g, 'InkWell(');
  cleaned = cleaned.replace(/const\s+Wrap\s*\(/g, 'Wrap(');
  cleaned = cleaned.replace(/const\s+SizedBox\s*\(\s*child\s*:/g, 'SizedBox(child:');
  cleaned = cleaned.replace(/const\s+DecoratedBox\s*\(/g, 'DecoratedBox(');
  cleaned = cleaned.replace(/const\s+Positioned\s*\(/g, 'Positioned(');
  cleaned = cleaned.replace(/const\s+Flexible\s*\(/g, 'Flexible(');
  cleaned = cleaned.replace(/const\s+ButtonStyle\s*\(/g, 'ButtonStyle(');
  cleaned = cleaned.replace(/const\s+WidgetStatePropertyAll\s*\(/g, 'WidgetStatePropertyAll(');

  return cleaned;
}

module.exports = { parseAndReplaceTextStyles, cleanCode };
