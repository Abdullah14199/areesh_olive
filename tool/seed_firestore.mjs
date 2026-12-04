// Uploads tool/seed/*.json to Firestore and (optionally) makes a user admin.
//
// 1. Firebase console → Project settings → Service accounts → Generate new private key
//    (keep this file private, never commit it).
// 2. cd tool && npm install firebase-admin
// 3. node seed_firestore.mjs ../service-account.json [admin-email]
import { readFileSync } from 'node:fs';
import { initializeApp, cert } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import { getAuth } from 'firebase-admin/auth';

const [keyPath, adminEmail] = process.argv.slice(2);
if (!keyPath) {
  console.error('Usage: node seed_firestore.mjs <service-account.json> [admin-email]');
  process.exit(1);
}

initializeApp({ credential: cert(JSON.parse(readFileSync(keyPath, 'utf8'))) });
const db = getFirestore();

for (const col of ['products', 'recipes']) {
  const data = JSON.parse(readFileSync(new URL(`./seed/${col}.json`, import.meta.url), 'utf8'));
  const batch = db.batch();
  for (const [id, doc] of Object.entries(data)) batch.set(db.collection(col).doc(id), doc);
  await batch.commit();
  console.log(`Seeded ${Object.keys(data).length} ${col}`);
}

if (adminEmail) {
  const user = await getAuth().getUserByEmail(adminEmail);
  await getAuth().setCustomUserClaims(user.uid, { admin: true });
  console.log(`${adminEmail} is now an admin (sign out/in to refresh).`);
}
