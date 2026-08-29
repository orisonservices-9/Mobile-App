const { execSync } = require('child_process');
const content = execSync('git show HEAD:lib/src/screens/home_shell.dart').toString('utf8');
const lines = content.split('\n');
lines.forEach((l, i) => {
  if (l.match(/^class\s+/)) console.log(i+1, l);
});
