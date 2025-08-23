const Mustache = require('mustache');
const fs = require('fs');
const path = require('path');

const base = path.resolve('_redocly');

// Recursively collect all .html files under _redocly (except the index we generate)
function walk(dir, acc = []) {
  for (const dirent of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, dirent.name);
    if (dirent.isDirectory()) {
      walk(full, acc);
    } else if (dirent.isFile() && dirent.name.endsWith('.html') && dirent.name !== 'index.html') {
      acc.push(path.relative(base, full));
    }
  }
  return acc;
}

// Step 1: Read the list of .html files (recursively)
const relHtml = fs.existsSync(base) ? walk(base) : [];

// Map to { dir, rest } where dir is the first path segment after _redocly/
// For files directly under _redocly/, dir is "" and rest is the filename.
const files = relHtml
  .map(rel => {
    const parts = rel.split(path.sep);
    const dir = parts.length > 1 ? parts[0] : '';
    const restRaw = parts.length > 1 ? parts.slice(1).join('/') : parts[0]; // force '/'
    const rest = restRaw.replace(/\.html$/i, ''); // drop trailing .html (case-insensitive)
      return { dir, rest, restRaw };
  })
  .sort((a, b) => a.dir.localeCompare(b.dir) || a.rest.localeCompare(b.rest));

console.log(files);

// Step 2: Read the Mustache template
const template = fs.readFileSync('index.mustache', 'utf8');

// Step 3: Render the template with the file list
const rendered = Mustache.render(template, { files });

// Step 4: Write the rendered output to index.html
fs.writeFileSync(path.join(base, 'index.html'), rendered);

console.log('index.html generated successfully!');
