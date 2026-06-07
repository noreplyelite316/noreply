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

const url = env.SUPABASE_URL || env.VITE_SUPABASE_URL;
const publishableKey = env.VITE_SUPABASE_PUBLISHABLE_KEY || env.SUPABASE_PUBLISHABLE_KEY;
const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || env.VITE_SUPABASE_SERVICE_ROLE_KEY;
console.log('URL:', url);
console.log('PUBLISHABLE KEY:', publishableKey ? publishableKey.slice(0, 8) + '...' : 'missing');
console.log('SERVICE KEY:', serviceKey ? serviceKey.slice(0, 8) + '...' : 'missing');

async function test(key, label) {
  console.log('---', label, '---');
  const client = createClient(url, key);
  try {
    const res = await client.storage.listBuckets();
    console.log(JSON.stringify(res, null, 2));
  } catch (err) {
    console.error(err);
  }
}

if (publishableKey) await test(publishableKey, 'publishable');
if (serviceKey) await test(serviceKey, 'service');
