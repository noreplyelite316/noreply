import { readFile } from 'node:fs/promises';
import { createClient } from '@supabase/supabase-js';

const envContent = await readFile(new URL('./.env', import.meta.url), 'utf8');
const env = Object.fromEntries(envContent
  .split(/\r?\n/)
  .filter((line) => !!line && !line.startsWith('#'))
  .map((line) => {
    const m = line.match(/^([^=]+)=(.*)$/);
    if (!m) return [];
    const key = m[1].trim();
    let value = m[2].trim();
    if (value.startsWith('"') && value.endsWith('"')) value = value.slice(1, -1);
    return [key, value];
  })
  .filter(Array.isArray)
);

const url = env.VITE_SUPABASE_URL || env.SUPABASE_URL;
const publishableKey = env.VITE_SUPABASE_PUBLISHABLE_KEY || env.SUPABASE_PUBLISHABLE_KEY;
const client = createClient(url, publishableKey);

const bucket = 'produtos';
console.log('Testing bucket:', bucket);
try {
  const listRes = await client.storage.from(bucket).list('', { limit: 5 });
  console.log('list:', JSON.stringify(listRes, null, 2));
} catch (err) {
  console.error('list error', err);
}
try {
  const pubRes = client.storage.from(bucket).getPublicUrl('test.jpg');
  console.log('public url:', JSON.stringify(pubRes, null, 2));
} catch (err) {
  console.error('public url error', err);
}
