// Godot reads the project theme before the first asset import. Import only
// the fonts under the same res:// paths first, without editing project.godot.
import { execFileSync } from 'node:child_process';
import { cpSync, mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

const fonts = 'assets/font';
// Keep Godot from importing npm packages and previous build outputs.
for (const dir of ['node_modules', 'dist']) {
  mkdirSync(dir, { recursive: true });
  writeFileSync(join(dir, '.gdignore'), '');
}
const temp = mkdtempSync(join(tmpdir(), 'godot-fonts-'));
try {
  writeFileSync(join(temp, 'project.godot'), 'config_version=5\n');
  cpSync(fonts, join(temp, fonts), {
    recursive: true,
    filter: file => file === fonts || /\.(ttf|otf)(\.import)?$/i.test(file),
  });
  execFileSync(process.env.GODOT_BIN || 'godot', ['--headless', '--path', temp, '--import'], { stdio: 'inherit' });
  cpSync(join(temp, '.godot/imported'), '.godot/imported', { recursive: true });
} finally {
  rmSync(temp, { recursive: true, force: true });
}
