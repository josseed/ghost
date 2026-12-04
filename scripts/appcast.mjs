#!/usr/bin/env node
// Escribe el appcast de Sparkle de un release a partir de su DMG notarizado:
//
//   node scripts/appcast.mjs <dmg> <edSignature> <length>   → dist/appcast.xml
//
// El workflow de release firma después el feed (sign_update incrusta la firma; la app la exige,
// SURequireSignedFeed) y lo adjunta al release. La app lo lee de
// releases/latest/download/appcast.xml (scripts/build-release.sh). Un solo DMG universal.
import { writeFileSync } from "node:fs";
import { basename } from "node:path";

const [dmg, signature, length] = process.argv.slice(2);
if (!dmg || !/^[A-Za-z0-9+/]+={0,2}$/.test(signature ?? "") || !/^\d+$/.test(length ?? "")) {
  console.error("uso: node scripts/appcast.mjs <dmg> <edSignature> <length>");
  process.exit(2);
}
const name = basename(dmg);
const version = /^Ghost-(\d+\.\d+\.\d+)\.dmg$/.exec(name)?.[1];
if (!version) throw new Error(`${name} no es un DMG de Ghost (Ghost-X.Y.Z.dmg)`);

const REPO = "https://github.com/josseed/ghost";

const xml = `<?xml version="1.0" encoding="utf-8"?>
<rss version="2.0" xmlns:sparkle="http://www.andymatuschak.org/xml-namespaces/sparkle">
  <channel>
    <title>Ghost</title>
    <link>${REPO}</link>
    <item>
      <title>Ghost ${version}</title>
      <pubDate>${new Date().toUTCString()}</pubDate>
      <sparkle:version>${version}</sparkle:version>
      <sparkle:shortVersionString>${version}</sparkle:shortVersionString>
      <sparkle:minimumSystemVersion>14.0</sparkle:minimumSystemVersion>
      <sparkle:fullReleaseNotesLink>${REPO}/releases/tag/v${version}</sparkle:fullReleaseNotesLink>
      <enclosure url="${REPO}/releases/download/v${version}/${name}" length="${length}" type="application/octet-stream" sparkle:edSignature="${signature}"/>
    </item>
  </channel>
</rss>
`;
const out = new URL("../dist/appcast.xml", import.meta.url);
writeFileSync(out, xml);
console.log(`escrito ${out.pathname}`);
