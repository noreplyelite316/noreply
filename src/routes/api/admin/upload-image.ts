import { createFileRoute } from "@tanstack/react-router";
import { supabaseAdmin } from "@/integrations/supabase/client.server";

const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type",
};

export const Route = createFileRoute("/api/admin/upload-image")({
  server: {
    handlers: {
      OPTIONS: async () => new Response(null, { status: 204, headers: CORS }),
      POST: async ({ request }) => {
        try {
          const form = await request.formData();
          const produtoId = String(form.get("produtoId") ?? "");
          if (!produtoId) return new Response(JSON.stringify({ ok: false, message: "produtoId obrigatório" }), { status: 400, headers: { "Content-Type": "application/json", ...CORS } });

          const files = form.getAll("files");
          if (!files.length) return new Response(JSON.stringify({ ok: false, message: "Nenhum arquivo enviado" }), { status: 400, headers: { "Content-Type": "application/json", ...CORS } });

          const uploaded: string[] = [];
          for (let i = 0; i < files.length; i++) {
            // @ts-ignore - runtime File/Blob from formData
            const f: any = files[i];
            const ext = (f.name || `img-${i}`).split('.').pop() ?? 'jpg';
            const path = `${produtoId}/${Date.now()}-${i}.${ext}`;
            const buffer = Buffer.from(await f.arrayBuffer());
            const { error } = await supabaseAdmin.storage.from('products').upload(path, buffer, { contentType: f.type });
            if (error) {
              console.error('[upload-image] supabaseAdmin upload error', error);
              return new Response(JSON.stringify({ ok: false, message: error.message }), { status: 500, headers: { "Content-Type": "application/json", ...CORS } });
            }
            const { data } = supabaseAdmin.storage.from('products').getPublicUrl(path);
            uploaded.push(data.publicUrl);
          }

          return new Response(JSON.stringify({ ok: true, urls: uploaded }), { status: 200, headers: { "Content-Type": "application/json", ...CORS } });
        } catch (err: any) {
          console.error('[upload-image] error', err);
          return new Response(JSON.stringify({ ok: false, message: String(err) }), { status: 500, headers: { "Content-Type": "application/json", ...CORS } });
        }
      },
    },
  },
});
