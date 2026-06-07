import { readFile } from 'node:fs/promises';
import { createClient } from '@supabase/supabase-js';

const envContent = await readFile(new URL('./.env', import.meta.url), 'utf8');
const env = Object.fromEntries(envContent
  .split(/\r?\n/)
  .filter(Boolean)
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
const key = env.VITE_SUPABASE_PUBLISHABLE_KEY || env.SUPABASE_PUBLISHABLE_KEY;
const client = createClient(url, key);
const slug = 'teste-direct-' + Date.now();
const payload = {
  nome: 'Teste Direct Save',
  slug,
  descricao: 'Teste insert anon',
  preco: 10,
  preco_promocional: null,
  preco_custo: 5,
  categoria_id: null,
  sku: 'TESTE-' + Date.now(),
  estoque_minimo: 1,
  ativo: true,
  destaque: false,
  material: 'Aço 316L',
  imagem_principal: null,
  imagem_url: null,
};

const { data, error } = await client.from('produtos').insert(payload).select('id').single();
console.log('insert data', data);
console.log('insert error', error);
if (data?.id) {
  const del = await client.from('produtos').delete().eq('id', data.id);
  console.log('cleanup', del);
}
