// Uploads the bundled content (assets/data/*.json) to Firestore so you can
// later edit prayers, festivals and deities online without an app update.
//
//   cd tool/firestore && npm install
//   GOOGLE_APPLICATION_CREDENTIALS=/path/to/service-account.json node upload_seed.mjs
//
// The app reads Firestore first, then its offline cache, then the bundled seed.
import { readFileSync } from 'node:fs';
import { initializeApp, applicationDefault } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';

initializeApp({ credential: applicationDefault() });
const db = getFirestore();
const files = { deities: 'deities', prayers: 'prayers', festivals: 'festivals', verses: 'verses', jaap_mantras: 'jaap_mantras' };

for (const [collection, file] of Object.entries(files)) {
  const items = JSON.parse(readFileSync(new URL(`../../assets/data/${file}.json`, import.meta.url), 'utf8'));
  for (let i = 0; i < items.length; i += 400) {
    const batch = db.batch();
    for (const item of items.slice(i, i + 400)) batch.set(db.collection(collection).doc(item.id), item);
    await batch.commit();
  }
  console.log(`${collection}: ${items.length} documents`);
}
