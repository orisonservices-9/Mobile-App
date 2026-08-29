const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

const root = 'C:\\myprojects\\Mobile-App';

console.log('1. Restoring leadership and teacher widget modules...');
execSync(`node C:\\Users\\Krishna\\.gemini\\antigravity-ide\\brain\\d1ee2028-10d1-42f9-b4fa-f0bedb5352cc\\scratch\\fix_leadership_modules.js`, { cwd: root, stdio: 'inherit' });
execSync(`node C:\\Users\\Krishna\\.gemini\\antigravity-ide\\brain\\d1ee2028-10d1-42f9-b4fa-f0bedb5352cc\\scratch\\fix_teacher_modules.js`, { cwd: root, stdio: 'inherit' });
execSync(`node C:\\Users\\Krishna\\.gemini\\antigravity-ide\\brain\\d1ee2028-10d1-42f9-b4fa-f0bedb5352cc\\scratch\\migrate_parent_screens.js`, { cwd: root, stdio: 'inherit' });
execSync(`node C:\\Users\\Krishna\\.gemini\\antigravity-ide\\brain\\d1ee2028-10d1-42f9-b4fa-f0bedb5352cc\\scratch\\fix_exam_and_ticket_modules.js`, { cwd: root, stdio: 'inherit' });

console.log('2. Running master clean extractor for screens...');
execSync(`node scratch/regenerate_complete_system.js`, { cwd: root, stdio: 'inherit' });

console.log('3. Transforming any remaining widgets to PlusJakartaSans typography...');
const { parseAndReplaceTextStyles, cleanCode } = require('./clean_helper.js');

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

const files = walk(path.join(root, 'lib')).filter(f => !f.includes('core\\theme') && !f.includes('core/theme'));
files.forEach(f => {
  let content = fs.readFileSync(f, 'utf8');
  let newContent = cleanCode(content);
  if (newContent !== content) {
    fs.writeFileSync(f, newContent);
  }
});

console.log('Finished master clean regeneration!');
