const { execSync } = require('child_process');
const list = execSync('git ls-tree -r --name-only HEAD lib/').toString('utf8').trim().split('\n');
list.forEach(f => {
  if (!f.endsWith('.dart')) return;
  const content = execSync(`git show "HEAD:${f}"`).toString('utf8');
  if (content.includes('ParentHomeScreen')) console.log('ParentHomeScreen in', f);
  if (content.includes('AcademicsScreen')) console.log('AcademicsScreen in', f);
  if (content.includes('ParentProfileScreen')) console.log('ParentProfileScreen in', f);
});
