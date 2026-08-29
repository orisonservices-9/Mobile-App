const fs = require('fs');
const path = require('path');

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

const files = walk('lib');
const affected = new Set();
files.forEach(f => {
  const content = fs.readFileSync(f, 'utf8');
  const lines = content.split('\n');
  lines.forEach((line, idx) => {
    if (line.match(/TextStyleHelper\.instance\.[,\s)]/) || line.match(/TextStyleHelper\.instance\.\./)) {
      affected.add(f);
    }
  });
});

console.log('Affected files count:', affected.size);
affected.forEach(f => console.log(f));
