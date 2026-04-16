#!/bin/bash
set -euo pipefail

# Only run in remote (Claude Code on the web) environments
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

echo "Installing npm dependencies..."
cd "$CLAUDE_PROJECT_DIR"
npm install

echo "Seeding data directories..."
node - <<'EOF'
import { mkdirSync, existsSync, writeFileSync } from "node:fs";
import { join } from "node:path";

const ROOT = process.env.CLAUDE_PROJECT_DIR || process.cwd();
const dataDir = join(ROOT, "data");
const uploadsDir = join(ROOT, "public", "uploads");
const exportsDir = join(dataDir, "exports");
const fontCacheDir = join(dataDir, ".font-cache");

for (const dir of [dataDir, uploadsDir, exportsDir, fontCacheDir]) {
  mkdirSync(dir, { recursive: true });
}

const seeds = {
  "brand.json": {
    name: "",
    colors: {
      primary: "#1a1a2e",
      secondary: "#16213e",
      accent: "#e94560",
      background: "#ffffff",
      surface: "#f5f5f5",
    },
    fonts: { heading: "Inter", body: "Inter" },
    customFonts: [],
    logoPath: null,
    styleKeywords: [],
    createdAt: "",
    updatedAt: "",
  },
  "carousels.json": { carousels: [] },
  "templates.json": { templates: [] },
  "staged-actions.json": { actions: [] },
  "style-presets.json": { presets: [] },
};

for (const [name, contents] of Object.entries(seeds)) {
  const filePath = join(dataDir, name);
  if (!existsSync(filePath)) {
    writeFileSync(filePath, JSON.stringify(contents), "utf-8");
    console.log(`  Created data/${name}`);
  }
}
EOF

echo "Setup complete."
