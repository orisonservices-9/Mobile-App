const fs = require('fs');
const path = require('path');

function walk(dir) {
  let r = [];
  fs.readdirSync(dir).forEach(f => {
    f = path.join(dir, f);
    if (fs.statSync(f).isDirectory()) r = r.concat(walk(f));
    else if (f.endsWith('.dart') && !f.includes('shimmer') && !f.includes('bloc') && !f.includes('models')) r.push(f);
  });
  return r;
}

const files = [...walk('lib/parent'), ...walk('lib/teacher'), ...walk('lib/leadership')];

files.forEach(f => {
  const c = fs.readFileSync(f, 'utf8');
  let info = [];
  if (c.includes('CircularProgressIndicator')) info.push('CircularProgressIndicator');
  if (c.includes('as ParentReady')) info.push('as ParentReady');
  if (c.includes('as TeacherReady')) info.push('as TeacherReady');
  if (c.includes('as LeadershipReady')) info.push('as LeadershipReady');
  if (c.includes('is! ParentReady')) info.push('is! ParentReady');
  if (c.includes('is! TeacherReady')) info.push('is! TeacherReady');
  if (c.includes('is! LeadershipReady')) info.push('is! LeadershipReady');
  if (c.includes('Shimmer')) info.push('hasShimmer');
  if (c.includes('BlocBuilder') || c.includes('BlocConsumer') || c.includes('context.watch')) info.push('usesBloc');
  
  if (info.length > 0) {
    console.log(f.replace('lib\\', '') + ' -> ' + info.join(', '));
  }
});
