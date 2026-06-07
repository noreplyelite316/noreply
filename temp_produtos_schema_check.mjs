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
console.log({ url, usingKey: key?.slice(0, 10) + '...' });
const client = createClient(url, key);

const categoria = await client.from('categorias').select('id').limit(1).single();
console.log('categoria query', categoria.error?.message ?? 'ok', categoria.data);

const produtoSelect = await client.from('produtos').select('id, nome, slug, badge').limit(1);
console.log('produtos select', produtoSelect.error?.message ?? 'ok', produtoSelect.data?.length);

const columns = await client.from('information_schema.columns').select('column_name, data_type').eq('table_name', 'produtos').order('column_name');
console.log('columns error', columns.error?.message ?? 'ok');
console.log(columns.data?.map((c) => c.column_name));

if (categoria.data?.id) {
  const payload = {
    nome: 'Teste anon insert ' + Date.now(),
    slug: 'teste-anon-' + Date.now(),
    descricao: 'Teste anon',
    preco: 10,
    preco_custo: 5,
    categoria_id: categoria.data.id,
    sku: 'TESTE-' + Date.now(),
    estoque_minimo: 1,
    ativo: true,
    destaque: false,
    material: 'Aço 316L'
  };
  const insertResult = await client.from('produtos').insert(payload).select('id').single();
  console.log('insert result', insertResult.error?.message ?? 'ok', insertResult.data);
  if (insertResult.data?.id) {
    const del = await client.from('produtos').delete().eq('id', insertResult.data.id);
    console.log('cleanup', del.error?.message ?? 'ok');
  }
}
