import fs from 'fs';
import { createClient } from '@supabase/supabase-js';
const env = fs.readFileSync('.env', 'utf8').split(/\r?\n/).filter(Boolean).reduce((acc, line) => {
  const m = line.match(/^([^=]+)=(.*)$/);
  if (!m) return acc;
  let [, key, value] = m;
  if (value.startsWith('"') && value.endsWith('"')) value = value.slice(1,-1);
  acc[key] = value;
  return acc;
}, {});
const supabase = createClient(env.VITE_SUPABASE_URL, env.VITE_SUPABASE_PUBLISHABLE_KEY);
const { data, error } = await supabase.from('categorias').select('id,nome,slug,descricao,imagem_url,ordem').limit(1);
console.log('categories', JSON.stringify({ data, error }, null, 2));
if (!data || data.length === 0) process.exit(0);
const id = data[0].id;
const payload = { nome: data[0].nome + ' TESTE', slug: data[0].slug, descricao: data[0].descricao, imagem_url: data[0].imagem_url, ordem: data[0].ordem };
const update = await supabase.from('categorias').update(payload).eq('id', id);
console.log('update', JSON.stringify(update, null, 2));
