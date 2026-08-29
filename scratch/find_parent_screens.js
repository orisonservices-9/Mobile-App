const { execSync } = require('child_process');
const content = execSync('git show "HEAD:lib/src/screens/parent_pages 2.dart"').toString('utf8');
console.log('parent_pages 2.dart size:', content.length);
if (content.includes('ParentHomeScreen')) console.log('ParentHomeScreen is here!');
if (content.includes('AcademicsScreen')) console.log('AcademicsScreen is here!');
if (content.includes('ParentProfileScreen')) console.log('ParentProfileScreen is here!');
