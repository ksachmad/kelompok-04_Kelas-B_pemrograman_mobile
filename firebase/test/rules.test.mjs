// Uji Security Rules dengan emulator Firestore.
// Jalankan: npm test   (butuh Java 11+ terpasang; emulator diunduh otomatis saat pertama kali)

import { test, before, after, beforeEach } from 'node:test';
import { readFileSync } from 'node:fs';
import { initializeTestEnvironment, assertSucceeds, assertFails } from '@firebase/rules-unit-testing';
import { doc, getDoc, setDoc, updateDoc, deleteDoc, serverTimestamp, Timestamp, collectionGroup, query, where, getDocs } from 'firebase/firestore';

let env;
const PELAJAR = { uid: 'pelajar1', email: 'pelajar@demo.id' };
const PELAJAR2 = { uid: 'pelajar2', email: 'lain@demo.id' };
const ADMIN = { uid: 'admin1', email: 'admin@demo.id' };

const db = u => env.authenticatedContext(u.uid, { email: u.email }).firestore();
const tamu = () => env.unauthenticatedContext().firestore();

const beasiswaBaru = uid => ({
  nama: 'Beasiswa Uji', kodeNegara: 'JP', namaNegara: 'Jepang', jenjang: 'S2', cakupan: 'Ditanggung penuh',
  deadline: Timestamp.fromDate(new Date(Date.now() + 86400000 * 30)), persyaratan: ['IELTS 6.5'],
  linkResmi: 'https://example.org/uji', dibuatOleh: uid, dibuatPada: serverTimestamp(), diperbaruiPada: serverTimestamp(),
});

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'studiluar-rules-test',
    firestore: { rules: readFileSync('firestore.rules', 'utf8'), host: '127.0.0.1', port: 8080 },
  });
});
after(async () => { await env.cleanup(); });
beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async ctx => {
    const f = ctx.firestore();
    await setDoc(doc(f, 'users', ADMIN.uid), { nama: 'Admin', email: ADMIN.email, role: 'admin', dibuatPada: Timestamp.now() });
    await setDoc(doc(f, 'users', PELAJAR.uid), { nama: 'Pelajar', email: PELAJAR.email, role: 'pelajar', dibuatPada: Timestamp.now() });
    await setDoc(doc(f, 'users', PELAJAR2.uid), { nama: 'Lain', email: PELAJAR2.email, role: 'pelajar', dibuatPada: Timestamp.now() });
    await setDoc(doc(f, 'beasiswa', 'b1'), { ...beasiswaBaru('seed'), dibuatPada: Timestamp.now(), diperbaruiPada: Timestamp.now() });
  });
});

// --- Register & role ---
test('register sebagai pelajar diizinkan', async () => {
  const u = { uid: 'baru', email: 'baru@demo.id' };
  await assertSucceeds(setDoc(doc(db(u), 'users', u.uid), { nama: 'Baru', email: u.email, role: 'pelajar', dibuatPada: serverTimestamp() }));
});
test('register langsung sebagai admin ditolak', async () => {
  const u = { uid: 'nakal', email: 'nakal@demo.id' };
  await assertFails(setDoc(doc(db(u), 'users', u.uid), { nama: 'Nakal', email: u.email, role: 'admin', dibuatPada: serverTimestamp() }));
});
test('pelajar mengubah role sendiri ditolak', async () => {
  await assertFails(updateDoc(doc(db(PELAJAR), 'users', PELAJAR.uid), { role: 'admin' }));
});
test('pelajar mengubah nama sendiri diizinkan', async () => {
  await assertSucceeds(updateDoc(doc(db(PELAJAR), 'users', PELAJAR.uid), { nama: 'Nama Baru' }));
});
test('admin mengangkat pelajar menjadi admin diizinkan', async () => {
  await assertSucceeds(updateDoc(doc(db(ADMIN), 'users', PELAJAR.uid), { role: 'admin' }));
});
test('admin menurunkan role dirinya sendiri ditolak', async () => {
  await assertFails(updateDoc(doc(db(ADMIN), 'users', ADMIN.uid), { role: 'pelajar' }));
});
test('pelajar membaca profil pelajar lain ditolak', async () => {
  await assertFails(getDoc(doc(db(PELAJAR), 'users', PELAJAR2.uid)));
});

// --- Beasiswa ---
test('tamu membaca beasiswa diizinkan', async () => {
  await assertSucceeds(getDoc(doc(tamu(), 'beasiswa', 'b1')));
});
test('pelajar menulis beasiswa ditolak', async () => {
  await assertFails(setDoc(doc(db(PELAJAR), 'beasiswa', 'b2'), beasiswaBaru(PELAJAR.uid)));
});
test('admin menambah beasiswa valid diizinkan', async () => {
  await assertSucceeds(setDoc(doc(db(ADMIN), 'beasiswa', 'b2'), beasiswaBaru(ADMIN.uid)));
});
test('admin menambah beasiswa dengan link http ditolak', async () => {
  await assertFails(setDoc(doc(db(ADMIN), 'beasiswa', 'b3'), { ...beasiswaBaru(ADMIN.uid), linkResmi: 'http://example.org' }));
});
test('admin menghapus beasiswa diizinkan, pelajar ditolak', async () => {
  await assertFails(deleteDoc(doc(db(PELAJAR), 'beasiswa', 'b1')));
  await assertSucceeds(deleteDoc(doc(db(ADMIN), 'beasiswa', 'b1')));
});

// --- Incaran ---
const incaran = () => ({ nama: 'Kyoto University', kodeNegara: 'JP', namaNegara: 'Jepang', situs: 'http://www.kyoto-u.ac.jp/', status: 'riset', dibuatPada: serverTimestamp(), diperbaruiPada: serverTimestamp() });
test('pelajar menyimpan incaran sendiri diizinkan', async () => {
  await assertSucceeds(setDoc(doc(db(PELAJAR), 'users', PELAJAR.uid, 'incaran', 'kyoto-u.ac.jp'), incaran()));
});
test('pelajar menulis incaran orang lain ditolak', async () => {
  await assertFails(setDoc(doc(db(PELAJAR), 'users', PELAJAR2.uid, 'incaran', 'kyoto-u.ac.jp'), incaran()));
});
test('status incaran di luar daftar ditolak', async () => {
  await assertFails(setDoc(doc(db(PELAJAR), 'users', PELAJAR.uid, 'incaran', 'kyoto-u.ac.jp'), { ...incaran(), status: 'lulus' }));
});

// --- Ikuti ---
const ikuti = () => ({ beasiswaId: 'b1', nama: 'Beasiswa Uji', deadline: Timestamp.now(), dibuatPada: serverTimestamp() });
test('pelajar mengikuti beasiswa yang ada diizinkan', async () => {
  await assertSucceeds(setDoc(doc(db(PELAJAR), 'users', PELAJAR.uid, 'ikuti', 'b1'), ikuti()));
});
test('mengikuti beasiswa yang tidak ada ditolak', async () => {
  await assertFails(setDoc(doc(db(PELAJAR), 'users', PELAJAR.uid, 'ikuti', 'tidak-ada'), { ...ikuti(), beasiswaId: 'tidak-ada' }));
});
test('hanya admin yang bisa query semua pengikut (collection group)', async () => {
  const q = f => query(collectionGroup(f, 'ikuti'), where('beasiswaId', '==', 'b1'));
  await assertFails(getDocs(q(db(PELAJAR))));
  await assertSucceeds(getDocs(q(db(ADMIN))));
});
