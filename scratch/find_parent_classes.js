const { execSync } = require('child_process');
const content = execSync('git show HEAD:lib/src/screens/parent_pages.dart').toString('utf8');
const lines = content.split('\n');
lines.forEach((l, i) => {
  if (l.match(/^class\s+[A-Z]/)) {
    console.log(i + 1, l);
  }
});
