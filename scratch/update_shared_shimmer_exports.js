const fs = require('fs');
const path = require('path');

const root = 'C:\\myprojects\\Mobile-App';
const sharedShimmerDir = path.join(root, 'lib', 'shared', 'widgets', 'shimmer');

fs.writeFileSync(path.join(sharedShimmerDir, 'app_shimmer.dart'), `export 'package:orison_parent_app/core/shimmer/app_shimmer.dart';\n`);
fs.writeFileSync(path.join(sharedShimmerDir, 'shimmer_box.dart'), `export 'package:orison_parent_app/core/shimmer/shimmer_box.dart';\n`);
fs.writeFileSync(path.join(sharedShimmerDir, 'shimmer_circle.dart'), `export 'package:orison_parent_app/core/shimmer/shimmer_circle.dart';\n`);
fs.writeFileSync(path.join(sharedShimmerDir, 'shimmer_text.dart'), `export 'package:orison_parent_app/core/shimmer/shimmer_text.dart';\n`);
fs.writeFileSync(path.join(sharedShimmerDir, 'shimmer_card.dart'), `export 'package:orison_parent_app/core/shimmer/shimmer_card.dart';\n`);

console.log('Shared shimmer exports updated!');
