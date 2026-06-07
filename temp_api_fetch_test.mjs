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
const categories = await client.from('categorias').select('id,nome').limit(1);
const categoryId = categories.data?.[0]?.id;

const response = await fetch('http://localhost:8082/api/admin/produtos', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  },
  body: JSON.stringify({
    produtoId: '',
    nome: 'Teste API completo',
    slug: 'teste-api-completo',
    descricao: 'Teste de API admin produtos',
    preco: 10,
    preco_promocional: null,
    preco_custo: 5,
    categoria_id: categoryId ?? '',
    sku: 'TESTEAPI',
    estoque_minimo: 1,
    ativo: true,
    destaque: false,
    material: 'Aço 316L',
    imagem_principal: null,
    imagem_url: null,
    variantes: [],
  }),
});
console.log('status', response.status);
console.log('headers', Object.fromEntries(response.headers.entries()));
const text = await response.text();
console.log('text', text.slice(0, 2000));
