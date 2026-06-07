import { createFileRoute } from "@tanstack/react-router";
import { supabaseAdmin } from "@/integrations/supabase/client.server";

const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type",
};

export const Route = createFileRoute("/api/admin/produtos")({
  server: {
    handlers: {
      OPTIONS: async () => new Response(null, { status: 204, headers: CORS }),
      POST: async ({ request }) => {
        try {
          const SUPABASE_SERVICE_ROLE_KEY = process.env.SUPABASE_SERVICE_ROLE_KEY || process.env.VITE_SUPABASE_SERVICE_ROLE_KEY;
          if (!SUPABASE_SERVICE_ROLE_KEY) {
            return new Response(JSON.stringify({ ok: false, message: "Missing Supabase service role key in environment. Add SUPABASE_SERVICE_ROLE_KEY or VITE_SUPABASE_SERVICE_ROLE_KEY." }), { status: 500, headers: { "Content-Type": "application/json", ...CORS } });
          }

          const body = await request.json();
          const produtoId = String(body.produtoId || "");
          const nome = String(body.nome || "").trim();
          const slug = String(body.slug || "").trim();
          const descricao = body.descricao ?? null;
          const preco = Number(body.preco ?? 0);
          const preco_promocional = body.preco_promocional != null ? Number(body.preco_promocional) : null;
          const preco_custo = Number(body.preco_custo ?? 0);
          const categoria_id = String(body.categoria_id || "").trim() || null;
          const sku = String(body.sku || "").trim();
          const estoque_minimo = Number(body.estoque_minimo ?? 0);
          const ativo = Boolean(body.ativo);
          const destaque = Boolean(body.destaque);
          const material = String(body.material || "").trim();
          const badge = body.badge ? String(body.badge).trim() : null;
          const imagem_principal = body.imagem_principal ?? null;
          const imagem_url = body.imagem_url ?? null;
          const variantes = Array.isArray(body.variantes) ? body.variantes : [];

          if (!nome) return new Response(JSON.stringify({ ok: false, message: "Nome obrigatório." }), { status: 400, headers: { "Content-Type": "application/json", ...CORS } });
          if (!categoria_id) return new Response(JSON.stringify({ ok: false, message: "Categoria obrigatória." }), { status: 400, headers: { "Content-Type": "application/json", ...CORS } });
          if (!preco || preco <= 0) return new Response(JSON.stringify({ ok: false, message: "Preço de venda inválido." }), { status: 400, headers: { "Content-Type": "application/json", ...CORS } });
          if (!preco_custo || preco_custo <= 0) return new Response(JSON.stringify({ ok: false, message: "Preço de custo inválido." }), { status: 400, headers: { "Content-Type": "application/json", ...CORS } });

          const payload = {
            nome,
            slug,
            descricao,
            preco,
            preco_promocional,
            preco_custo,
            categoria_id,
            sku,
            estoque_minimo,
            ativo,
            destaque,
            material,
            badge,
            imagem_principal,
            imagem_url,
          };

          let resultId = produtoId;
          if (produtoId) {
            const { error } = await supabaseAdmin.from("produtos").update(payload).eq("id", produtoId);
            if (error) {
              console.error("[produtos api] update error", error);
              return new Response(JSON.stringify({ ok: false, message: error.message }), { status: 500, headers: { "Content-Type": "application/json", ...CORS } });
            }
          } else {
            const { data, error } = await supabaseAdmin.from("produtos").insert(payload).select("id").single();
            if (error || !data) {
              console.error("[produtos api] insert error", error);
              return new Response(JSON.stringify({ ok: false, message: error?.message ?? "Falha ao cadastrar produto." }), { status: 500, headers: { "Content-Type": "application/json", ...CORS } });
            }
            resultId = data.id;
          }

          if (variantes.length) {
            const { error: deleteError } = await supabaseAdmin.from("variantes_produto").delete().eq("produto_id", resultId);
            if (deleteError) {
              console.error("[produtos api] delete variantes error", deleteError);
              return new Response(JSON.stringify({ ok: false, message: deleteError.message }), { status: 500, headers: { "Content-Type": "application/json", ...CORS } });
            }
            const enabledVariants = variantes.filter((v: any) => v.comprimento && Number(v.estoque) >= 0);
            if (enabledVariants.length) {
              const { error: insertError } = await supabaseAdmin.from("variantes_produto").insert(enabledVariants.map((v: any) => ({ produto_id: resultId, comprimento: v.comprimento, estoque: Number(v.estoque) })));
              if (insertError) {
                console.error("[produtos api] insert variantes error", insertError);
                return new Response(JSON.stringify({ ok: false, message: insertError.message }), { status: 500, headers: { "Content-Type": "application/json", ...CORS } });
              }
            }
          }

          return new Response(JSON.stringify({ ok: true, produtoId: resultId }), { status: 200, headers: { "Content-Type": "application/json", ...CORS } });
        } catch (err: any) {
          console.error("[produtos api] unexpected error", err);
          return new Response(JSON.stringify({ ok: false, message: String(err) }), { status: 500, headers: { "Content-Type": "application/json", ...CORS } });
        }
      },
    },
  },
});
