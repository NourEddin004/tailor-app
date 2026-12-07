// Creates a tailor (partner) account. Run by the admin, never in the app.
//
//   npm install firebase-admin
//   GOOGLE_APPLICATION_CREDENTIALS=service-account.json \
//     node tools/add_tailor.mjs 0791234567 "خياطة أبو محمد"
//
// Prints a random 6-digit PIN to give to the tailor.
import { randomInt } from 'node:crypto';
import admin from 'firebase-admin';

const [phone, shopName] = process.argv.slice(2);
if (!/^07[789]\d{7}$/.test(phone ?? '') || !shopName) {
  console.error('Usage: node tools/add_tailor.mjs 07XXXXXXXX "Shop name"');
  process.exit(1);
}

admin.initializeApp();
const pin = String(randomInt(100000, 1000000));
const user = await admin.auth().createUser({
  email: `${phone}@partners.invalid`,
  password: pin,
  displayName: shopName,
});
await admin.firestore().collection('tailors').doc(user.uid).set({
  phone,
  shopName,
  active: true,
  createdAt: admin.firestore.FieldValue.serverTimestamp(),
});
console.log(`Tailor created. Phone: ${phone}  PIN: ${pin}`);
