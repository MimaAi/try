const fs = require('fs-extra');
const path = require('path');

const projectRoot = path.resolve(__dirname, '..');
const buildDir = path.join(projectRoot, 'build');
const destDir = path.join(
  projectRoot,
  'desktop-java',
  'src',
  'main',
  'resources',
  'static'
);

async function copyBuild() {
  if (!fs.existsSync(buildDir)) {
    console.error('Build directory not found — run `npm run build` first');
    process.exit(1);
  }

  await fs.remove(destDir);
  await fs.ensureDir(destDir);
  await fs.copy(buildDir, destDir);
  // Ensure a safe index.html exists
  if (!fs.existsSync(path.join(destDir, 'index.html'))) {
    if (fs.existsSync(path.join(destDir, 'newtab.html'))) {
      await fs.copy(
        path.join(destDir, 'newtab.html'),
        path.join(destDir, 'index.html')
      );
    } else {
      await fs.writeFile(
        path.join(destDir, 'index.html'),
        '<html><body><a href="newtab.html">Open UI</a></body></html>'
      );
    }
  }

  console.log('Copied build ->', destDir);
}

copyBuild().catch((e) => {
  console.error(e);
  process.exit(1);
});
