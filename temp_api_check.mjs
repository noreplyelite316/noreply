import { request } from 'node:http';

const body = JSON.stringify({ produtoId: '', nome: 'Teste API', slug: 'teste-api', descricao: 'Teste', preco: 10, preco_promocional: null, preco_custo: 5, categoria_id: '', sku: 'TESTE', estoque_minimo: 1, ativo: true, destaque: false, material: 'Aço 316L', imagem_principal: null, imagem_url: null, variantes: [] });

const req = request('http://localhost:8082/api/admin/produtos', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Content-Length': Buffer.byteLength(body),
  },
}, (res) => {
  let data = '';
  res.on('data', (chunk) => { data += chunk; });
  res.on('end', () => {
    console.log('status', res.statusCode);
    console.log('body', data);
  });
});
req.on('error', (err) => console.error('error', err));
req.write(body);
req.end();
