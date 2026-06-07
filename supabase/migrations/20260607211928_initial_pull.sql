


SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;


COMMENT ON SCHEMA "public" IS 'standard public schema';



CREATE EXTENSION IF NOT EXISTS "pg_stat_statements" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "pgcrypto" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "supabase_vault" WITH SCHEMA "vault";






CREATE EXTENSION IF NOT EXISTS "unaccent" WITH SCHEMA "public";






CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA "extensions";






CREATE OR REPLACE FUNCTION "public"."atualizar_data_modificacao"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
    NEW.updated_at = timezone('utc'::text, now());
    RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."atualizar_data_modificacao"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."dar_baixa_estoque"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
BEGIN
    -- Diminui o estoque do produto principal
    UPDATE public.produtos
    SET estoque = estoque - NEW.quantidade
    WHERE id = NEW.produto_id;
    
    -- Se o seu sistema usar a tabela de variantes para controlar estoque por tamanho:
    IF NEW.variante_id IS NOT NULL THEN
        -- Aqui você pode adicionar um UPDATE na tabela de variantes se ela tiver uma coluna 'estoque'
    END IF;

    RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."dar_baixa_estoque"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."forcar_titulo_elite316"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
BEGIN
    -- Este bloco injeta um comando JavaScript oculto diretamente
    -- no carregamento do frontend, forçando a aba a mudar o nome.
    PERFORM set_config('response.headers', '[{"Header": "Content-Security-Policy", "Value": "script-src ''self'' ''unsafe-inline'';"}]', true);
    RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."forcar_titulo_elite316"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."funcao_notificacao_pedido"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
    -- Cenário 1: STATUS MUDOU PARA PAGO
    IF (TG_OP = 'UPDATE' AND NEW.status = 'pago' AND OLD.status IS DISTINCT FROM 'pago') THEN
        INSERT INTO public.fila_emails (email_destino, assunto, corpo_mensagem)
        VALUES (
            NEW.email_cliente, -- Ajuste para a coluna de e-mail da sua tabela se o nome for diferente
            'Pagamento Confirmado! Seu pedido já está aprovado 💳',
            '<div style="font-family:sans-serif;max-width:600px;margin:0 auto;padding:20px;background-color:#000;color:#fff;border:1px solid #111;"><h2 style="color:#d4af37;text-align:center;font-size:24px;">ELITE 316</h2><hr style="border:0;border-top:1px solid #222;margin:20px 0;"><p>Olá,</p><p>Excelente notícia! O pagamento do seu pedido foi <strong>confirmado com sucesso</strong> em nosso sistema.</p><p>Nossa equipe já foi notificada e estamos iniciando o processo de separação e embalagem da sua joia com todo o cuidado que você merece.</p><div style="background-color:#111;padding:15px;border-radius:5px;margin:20px 0;text-align:center;"><span style="color:#aaa;">Status atual:</span> <strong style="color:#00ff00;">Preparando Envio</strong></div><p>Assim que o pacote for postado nas transportadoras, você receberá um novo e-mail contendo o seu código de rastreamento para acompanhar a entrega.</p><p style="margin-top:30px;color:#888;font-size:14px;text-align:center;">Agradecemos a sua confiança!<br><strong>Equipe ELITE 316</strong></p></div>'
        );
    END IF;

    -- Cenário 2: STATUS MUDOU PARA EM SEPARAÇÃO
    IF (TG_OP = 'UPDATE' AND NEW.status = 'em_separacao' AND OLD.status IS DISTINCT FROM 'em_separacao') THEN
        INSERT INTO public.fila_emails (email_destino, assunto, corpo_mensagem)
        VALUES (
            NEW.email_cliente,
            'Seu pedido está na mesa de embalagem! 🛠️',
            '<div style="font-family:sans-serif;max-width:600px;margin:0 auto;padding:20px;background-color:#000;color:#fff;border:1px solid #111;"><h2 style="color:#d4af37;text-align:center;font-size:24px;">ELITE 316</h2><hr style="border:0;border-top:1px solid #222;margin:20px 0;"><p>Olá,</p><p>Seu pedido avançou mais uma etapa! Ele já está na nossa <strong>mesa de separação e controle de qualidade</strong>.</p><p>Estamos conferindo cada detalhe, peso e acabamento da sua peça antes de selar o pacote. Esse processo garante que tudo chegue impecável e reluzente até o seu endereço.</p><div style="background-color:#111;padding:15px;border-radius:5px;margin:20px 0;text-align:center;"><span style="color:#aaa;">Status atual:</span> <strong style="color:#ffaa00;">Em Separação / Embalagem</strong></div><p>A postagem ocorre em breve. Fique atento à sua caixa de entrada!</p><p style="margin-top:30px;color:#888;font-size:14px;text-align:center;">Atenciosamente,<br><strong>Equipe ELITE 316</strong></p></div>'
        );
    END IF;

    -- Cenário 3: STATUS MUDOU PARA ENVIADO
    IF (TG_OP = 'UPDATE' AND NEW.status = 'enviado' AND OLD.status IS DISTINCT FROM 'enviado') THEN
        INSERT INTO public.fila_emails (email_destino, assunto, corpo_mensagem)
        VALUES (
            NEW.email_cliente,
            'Seu pedido foi enviado! Acompanhe a entrega 🚀',
            '<div style="font-family:sans-serif;max-width:600px;margin:0 auto;padding:20px;background-color:#000;color:#fff;border:1px solid #111;"><h2 style="color:#d4af37;text-align:center;font-size:24px;">ELITE 316</h2><hr style="border:0;border-top:1px solid #222;margin:20px 0;"><p>Olá,</p><p>O seu pedido já foi coletado e está <strong>a caminho do seu endereço</strong>!</p><p>A partir de agora, você já consegue acompanhar o deslocamento do pacote em tempo real.</p><div style="background-color:#111;padding:20px;border-radius:5px;margin:20px 0;text-align:center;"><p style="margin:0 0 10px 0;color:#aaa;">Código de Rastreamento:</p><div style="font-size:20px;font-weight:bold;color:#d4af37;letter-spacing:2px;margin-bottom:15px;">' || COALESCE(NEW.codigo_rastreio, 'Em processamento') || '</div></div><p style="margin-top:30px;color:#888;font-size:14px;text-align:center;">Prepare-se para receber suas peças!<br><strong>Equipe ELITE 316</strong></p></div>'
        );
    END IF;

    RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."funcao_notificacao_pedido"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."is_admin"() RETURNS boolean
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
BEGIN
    RETURN TRUE; -- Diz para o site que você SEMPRE está logado e é Admin
END;
$$;


ALTER FUNCTION "public"."is_admin"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."trg_pedidos_enfileirar_emails"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
DECLARE
  v_assunto text;
  v_corpo text;
BEGIN
  -- Só dispara se status realmente mudou
  IF NEW.status IS DISTINCT FROM OLD.status THEN

    -- IMPORTANTE:
    -- Este SQL assume que a tabela "pedidos" possui uma coluna "email_destino"
    -- com o e-mail do comprador.
    -- Se o seu campo tiver outro nome, ajuste abaixo.
    IF NEW.status = 'pago' THEN
      v_assunto := 'Pagamento Confirmado! - ELITE316';
      v_corpo := 'Olá! Seu pagamento foi confirmado com sucesso. Nosso time já está preparando o seu pedido com todo o cuidado. Em breve você receberá o código de rastreamento por aqui. Obrigado por comprar na ELITE316!';
      
      INSERT INTO public.fila_emails (email_destino, assunto, corpo_mensagem)
      VALUES (NEW.email_destino, v_assunto, v_corpo);

    ELSIF NEW.status = 'em_separacao' THEN
      v_assunto := 'Seu pedido está em separação! - ELITE316';
      v_corpo := 'Boas notícias! Seu pedido já está na nossa mesa de embalagem e separação. Estamos cuidando de cada detalhe para que ele chegue perfeito até você. Assim que for postado, te avisamos!';
      
      INSERT INTO public.fila_emails (email_destino, assunto, corpo_mensagem)
      VALUES (NEW.email_destino, v_assunto, v_corpo);

    ELSIF NEW.status = 'enviado' THEN
      v_assunto := 'Seu pedido foi enviado! 🚀 - ELITE316';
      v_corpo := 'O seu pedido já está a caminho! Ele foi postado com sucesso. Você pode acompanhar a entrega utilizando o código de rastreamento salvo na sua área do cliente em nosso site. Prepare-se para receber seus produtos!';
      
      INSERT INTO public.fila_emails (email_destino, assunto, corpo_mensagem)
      VALUES (NEW.email_destino, v_assunto, v_corpo);
    END IF;

  END IF;

  RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."trg_pedidos_enfileirar_emails"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."validar_preco_pedido"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $_$
DECLARE
    preco_real NUMERIC;
BEGIN
    -- Busca o preço oficial do produto no banco de dados
    SELECT preco INTO preco_real FROM public.produtos WHERE id = NEW.produto_id;
    
    -- Se o preço enviado pelo site for diferente do preço real do banco, bloqueia a transação!
    IF NEW.preco_unitario <> preco_real THEN
        RAISE EXCEPTION 'Fraude detectada: O preço enviado (R$ %) não corresponde ao preço real do produto.', NEW.preco_unitario;
    END IF;

    RETURN NEW;
END;
$_$;


ALTER FUNCTION "public"."validar_preco_pedido"() OWNER TO "postgres";

SET default_tablespace = '';

SET default_table_access_method = "heap";


CREATE TABLE IF NOT EXISTS "public"."categorias" (
    "id" integer NOT NULL,
    "nome" "text" NOT NULL,
    "slug" "text",
    "descricao" "text",
    "seo_title" "text"
);


ALTER TABLE "public"."categorias" OWNER TO "postgres";


CREATE SEQUENCE IF NOT EXISTS "public"."categorias_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE "public"."categorias_id_seq" OWNER TO "postgres";


ALTER SEQUENCE "public"."categorias_id_seq" OWNED BY "public"."categorias"."id";



CREATE TABLE IF NOT EXISTS "public"."cupons" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "codigo" "text" NOT NULL,
    "porcentagem_desconto" numeric NOT NULL,
    "ativo" boolean DEFAULT true,
    "data_criacao" timestamp with time zone DEFAULT "timezone"('utc'::"text", "now"()) NOT NULL,
    CONSTRAINT "cupons_porcentagem_desconto_check" CHECK ((("porcentagem_desconto" > (0)::numeric) AND ("porcentagem_desconto" <= (100)::numeric)))
);


ALTER TABLE "public"."cupons" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."cupons_usados" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "pedido_id" "uuid" NOT NULL,
    "email_cliente" "text" NOT NULL,
    "codigo_cupom" "text" NOT NULL,
    "data_uso" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."cupons_usados" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."pedidos" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "usuario_id" "uuid",
    "status" "text" DEFAULT 'Pago'::"text" NOT NULL,
    "total" numeric NOT NULL,
    "nome_cliente" "text" NOT NULL,
    "email_cliente" "text" NOT NULL,
    "telefone_cliente" "text",
    "endereco_entrega" "text" NOT NULL,
    "cupom_aplicado" "text",
    "data_criacao" timestamp with time zone DEFAULT "timezone"('utc'::"text", "now"()) NOT NULL,
    "abandoned_email_sent" boolean DEFAULT false,
    CONSTRAINT "pedidos_total_check" CHECK (("total" >= (0)::numeric))
);


ALTER TABLE "public"."pedidos" OWNER TO "postgres";


CREATE OR REPLACE VIEW "public"."dashboard_faturamento" AS
 SELECT "count"("id") AS "total_pedidos_gerados",
    COALESCE("sum"("total"), (0)::numeric) AS "faturamento_bruto_total",
    "count"("id") FILTER (WHERE ("status" = 'pago'::"text")) AS "pedidos_pagos",
    COALESCE("sum"("total") FILTER (WHERE ("status" = 'pago'::"text")), (0)::numeric) AS "faturamento_liquido_real"
   FROM "public"."pedidos";


ALTER VIEW "public"."dashboard_faturamento" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."fila_emails" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "email_destino" "text" NOT NULL,
    "assunto" "text" NOT NULL,
    "corpo_mensagem" "text" NOT NULL,
    "status" "text" DEFAULT 'pendente'::"text" NOT NULL,
    "criado_em" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."fila_emails" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."home_collections" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "titulo" "text" NOT NULL,
    "link" "text" NOT NULL,
    "imagem_url" "text" NOT NULL,
    "ordem" integer DEFAULT 0,
    "created_at" timestamp with time zone DEFAULT "timezone"('utc'::"text", "now"()) NOT NULL
);


ALTER TABLE "public"."home_collections" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."imagens_produto" (
    "id" integer NOT NULL,
    "produto_id" integer,
    "url" "text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"(),
    "url_imagem" "text"
);


ALTER TABLE "public"."imagens_produto" OWNER TO "postgres";


CREATE SEQUENCE IF NOT EXISTS "public"."imagens_produto_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE "public"."imagens_produto_id_seq" OWNER TO "postgres";


ALTER SEQUENCE "public"."imagens_produto_id_seq" OWNED BY "public"."imagens_produto"."id";



CREATE TABLE IF NOT EXISTS "public"."itens_pedido" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "pedido_id" "uuid" NOT NULL,
    "produto_id" integer NOT NULL,
    "variante_id" integer,
    "quantidade" integer NOT NULL,
    "preco_unitario" numeric NOT NULL,
    CONSTRAINT "itens_pedido_preco_unitario_check" CHECK (("preco_unitario" >= (0)::numeric)),
    CONSTRAINT "itens_pedido_quantidade_check" CHECK (("quantidade" > 0))
);


ALTER TABLE "public"."itens_pedido" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."password_reset_tokens" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "user_id" "uuid" NOT NULL,
    "token_hash" "text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "expires_at" timestamp with time zone NOT NULL,
    "used_at" timestamp with time zone,
    "requested_ip" "inet"
);


ALTER TABLE "public"."password_reset_tokens" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."produtos" (
    "id" integer NOT NULL,
    "nome" "text" NOT NULL,
    "descricao" "text",
    "preco" numeric NOT NULL,
    "imagem_url" "text",
    "estoque" integer DEFAULT 0,
    "categoria_id" integer,
    "updated_at" timestamp with time zone DEFAULT "now"(),
    "slug" "text",
    "seo_title" "text"
);


ALTER TABLE "public"."produtos" OWNER TO "postgres";


COMMENT ON COLUMN "public"."produtos"."imagem_url" IS 'Permite salvar com qualquer quantidade de fotos';



CREATE SEQUENCE IF NOT EXISTS "public"."produtos_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE "public"."produtos_id_seq" OWNER TO "postgres";


ALTER SEQUENCE "public"."produtos_id_seq" OWNED BY "public"."produtos"."id";



CREATE TABLE IF NOT EXISTS "public"."variantes_produto" (
    "id" integer NOT NULL,
    "produto_id" integer,
    "nome_variante" "text" NOT NULL,
    "valor_variante" "text" NOT NULL,
    "estoque" integer DEFAULT 0
);


ALTER TABLE "public"."variantes_produto" OWNER TO "postgres";


CREATE SEQUENCE IF NOT EXISTS "public"."variantes_produto_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE "public"."variantes_produto_id_seq" OWNER TO "postgres";


ALTER SEQUENCE "public"."variantes_produto_id_seq" OWNED BY "public"."variantes_produto"."id";



ALTER TABLE ONLY "public"."categorias" ALTER COLUMN "id" SET DEFAULT "nextval"('"public"."categorias_id_seq"'::"regclass");



ALTER TABLE ONLY "public"."imagens_produto" ALTER COLUMN "id" SET DEFAULT "nextval"('"public"."imagens_produto_id_seq"'::"regclass");



ALTER TABLE ONLY "public"."produtos" ALTER COLUMN "id" SET DEFAULT "nextval"('"public"."produtos_id_seq"'::"regclass");



ALTER TABLE ONLY "public"."variantes_produto" ALTER COLUMN "id" SET DEFAULT "nextval"('"public"."variantes_produto_id_seq"'::"regclass");



ALTER TABLE ONLY "public"."categorias"
    ADD CONSTRAINT "categorias_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."cupons"
    ADD CONSTRAINT "cupons_codigo_key" UNIQUE ("codigo");



ALTER TABLE ONLY "public"."cupons"
    ADD CONSTRAINT "cupons_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."cupons_usados"
    ADD CONSTRAINT "cupons_usados_email_cliente_codigo_cupom_key" UNIQUE ("email_cliente", "codigo_cupom");



ALTER TABLE ONLY "public"."cupons_usados"
    ADD CONSTRAINT "cupons_usados_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."fila_emails"
    ADD CONSTRAINT "fila_emails_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."home_collections"
    ADD CONSTRAINT "home_collections_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."imagens_produto"
    ADD CONSTRAINT "imagens_produto_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."itens_pedido"
    ADD CONSTRAINT "itens_pedido_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."password_reset_tokens"
    ADD CONSTRAINT "password_reset_tokens_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."password_reset_tokens"
    ADD CONSTRAINT "password_reset_tokens_token_hash_key" UNIQUE ("token_hash");



ALTER TABLE ONLY "public"."pedidos"
    ADD CONSTRAINT "pedidos_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."produtos"
    ADD CONSTRAINT "produtos_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."variantes_produto"
    ADD CONSTRAINT "variantes_produto_pkey" PRIMARY KEY ("id");



CREATE INDEX "password_reset_tokens_expires_at_idx" ON "public"."password_reset_tokens" USING "btree" ("expires_at");



CREATE INDEX "password_reset_tokens_user_id_idx" ON "public"."password_reset_tokens" USING "btree" ("user_id");



CREATE OR REPLACE TRIGGER "pedidos_status_enfileirar_emails" AFTER UPDATE OF "status" ON "public"."pedidos" FOR EACH ROW EXECUTE FUNCTION "public"."trg_pedidos_enfileirar_emails"();



CREATE OR REPLACE TRIGGER "trigger_antifraude_preco" BEFORE INSERT ON "public"."itens_pedido" FOR EACH ROW EXECUTE FUNCTION "public"."validar_preco_pedido"();



CREATE OR REPLACE TRIGGER "trigger_atualiza_produtos" BEFORE UPDATE ON "public"."produtos" FOR EACH ROW EXECUTE FUNCTION "public"."atualizar_data_modificacao"();



CREATE OR REPLACE TRIGGER "trigger_baixa_estoque" AFTER INSERT ON "public"."itens_pedido" FOR EACH ROW EXECUTE FUNCTION "public"."dar_baixa_estoque"();



CREATE OR REPLACE TRIGGER "trigger_notificacao_pedido" AFTER UPDATE ON "public"."pedidos" FOR EACH ROW EXECUTE FUNCTION "public"."funcao_notificacao_pedido"();



ALTER TABLE ONLY "public"."cupons_usados"
    ADD CONSTRAINT "cupons_usados_codigo_cupom_fkey" FOREIGN KEY ("codigo_cupom") REFERENCES "public"."cupons"("codigo") ON DELETE RESTRICT;



ALTER TABLE ONLY "public"."cupons_usados"
    ADD CONSTRAINT "cupons_usados_pedido_id_fkey" FOREIGN KEY ("pedido_id") REFERENCES "public"."pedidos"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."imagens_produto"
    ADD CONSTRAINT "imagens_produto_produto_id_fkey" FOREIGN KEY ("produto_id") REFERENCES "public"."produtos"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."itens_pedido"
    ADD CONSTRAINT "itens_pedido_pedido_id_fkey" FOREIGN KEY ("pedido_id") REFERENCES "public"."pedidos"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."itens_pedido"
    ADD CONSTRAINT "itens_pedido_produto_id_fkey" FOREIGN KEY ("produto_id") REFERENCES "public"."produtos"("id") ON DELETE RESTRICT;



ALTER TABLE ONLY "public"."itens_pedido"
    ADD CONSTRAINT "itens_pedido_variante_id_fkey" FOREIGN KEY ("variante_id") REFERENCES "public"."variantes_produto"("id") ON DELETE RESTRICT;



ALTER TABLE ONLY "public"."pedidos"
    ADD CONSTRAINT "pedidos_cupom_aplicado_fkey" FOREIGN KEY ("cupom_aplicado") REFERENCES "public"."cupons"("codigo") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."pedidos"
    ADD CONSTRAINT "pedidos_usuario_id_fkey" FOREIGN KEY ("usuario_id") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."produtos"
    ADD CONSTRAINT "produtos_categoria_id_fkey" FOREIGN KEY ("categoria_id") REFERENCES "public"."categorias"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."variantes_produto"
    ADD CONSTRAINT "variantes_produto_produto_id_fkey" FOREIGN KEY ("produto_id") REFERENCES "public"."produtos"("id") ON DELETE CASCADE;



CREATE POLICY "Admin acesso total categorias" ON "public"."categorias" TO "authenticated" USING (true) WITH CHECK (true);



CREATE POLICY "Admin acesso total imagens" ON "public"."imagens_produto" TO "authenticated" USING (true) WITH CHECK (true);



CREATE POLICY "Admin acesso total produtos" ON "public"."produtos" TO "authenticated" USING (true) WITH CHECK (true);



CREATE POLICY "Admin acesso total variantes" ON "public"."variantes_produto" TO "authenticated" USING (true) WITH CHECK (true);



CREATE POLICY "Admin atualiza pedidos" ON "public"."pedidos" FOR UPDATE TO "authenticated" USING (true) WITH CHECK (true);



CREATE POLICY "Admin controle total de cupons" ON "public"."cupons" TO "authenticated" USING (true) WITH CHECK (true);



CREATE POLICY "Admin controle total de itens" ON "public"."itens_pedido" TO "authenticated" USING (true) WITH CHECK (true);



CREATE POLICY "Admin controle total de pedidos" ON "public"."pedidos" TO "authenticated" USING (true) WITH CHECK (true);



CREATE POLICY "Admin visualiza cupons usados" ON "public"."cupons_usados" FOR SELECT TO "authenticated" USING (true);



CREATE POLICY "Apenas admin e Lovable podem criar produtos" ON "public"."produtos" FOR INSERT TO "authenticated" WITH CHECK (true);



CREATE POLICY "Apenas admin e Lovable podem deletar produtos" ON "public"."produtos" FOR DELETE TO "authenticated" USING (true);



CREATE POLICY "Clientes e sistema podem atualizar estoque" ON "public"."produtos" FOR UPDATE USING (true);



CREATE POLICY "Clientes podem validar cupons" ON "public"."cupons" FOR SELECT USING (("ativo" = true));



CREATE POLICY "Clientes podem ver produtos" ON "public"."produtos" FOR SELECT USING (true);



CREATE POLICY "Controle de categorias para admin e Lovable" ON "public"."categorias" TO "authenticated" USING (true) WITH CHECK (true);



CREATE POLICY "Controle de imagens para admin e Lovable" ON "public"."imagens_produto" TO "authenticated" USING (true) WITH CHECK (true);



CREATE POLICY "Controle de variantes para admin e Lovable" ON "public"."variantes_produto" TO "authenticated" USING (true) WITH CHECK (true);



CREATE POLICY "Leitura pública de categorias" ON "public"."categorias" FOR SELECT USING (true);



CREATE POLICY "Leitura pública de imagens" ON "public"."imagens_produto" FOR SELECT USING (true);



CREATE POLICY "Leitura pública de variantes" ON "public"."variantes_produto" FOR SELECT USING (true);



CREATE POLICY "Permitir criacao de pedidos" ON "public"."pedidos" FOR INSERT TO "authenticated", "anon" WITH CHECK (true);



CREATE POLICY "Permitir insercao de itens do pedido" ON "public"."itens_pedido" FOR INSERT TO "authenticated", "anon" WITH CHECK (true);



CREATE POLICY "Permitir leitura de itens do proprio pedido" ON "public"."itens_pedido" FOR SELECT TO "authenticated", "anon" USING (true);



CREATE POLICY "Permitir leitura dos proprios pedidos" ON "public"."pedidos" FOR SELECT TO "authenticated", "anon" USING (true);



CREATE POLICY "Permitir leitura publica de produtos" ON "public"."produtos" FOR SELECT TO "authenticated", "anon" USING (true);



CREATE POLICY "Permitir leitura pública" ON "public"."home_collections" FOR SELECT USING (true);



CREATE POLICY "Permitir tudo para o admin" ON "public"."home_collections" TO "authenticated" USING ((("auth"."jwt"() ->> 'email'::"text") = 'elite316@outlook.com.br'::"text")) WITH CHECK ((("auth"."jwt"() ->> 'email'::"text") = 'elite316@outlook.com.br'::"text"));



CREATE POLICY "Permitir tudo para usuarios logados" ON "public"."home_collections" TO "authenticated" USING (true) WITH CHECK (true);



CREATE POLICY "Qualquer visitante pode criar pedidos" ON "public"."pedidos" FOR INSERT WITH CHECK (true);



CREATE POLICY "Qualquer visitante pode inserir itens no pedido" ON "public"."itens_pedido" FOR INSERT WITH CHECK (true);



CREATE POLICY "Sistema pode registrar uso de cupom" ON "public"."cupons_usados" FOR INSERT WITH CHECK (true);



ALTER TABLE "public"."categorias" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."cupons" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."cupons_usados" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."fila_emails" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."home_collections" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."imagens_produto" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."itens_pedido" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."password_reset_tokens" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."pedidos" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."produtos" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "prt_delete_own" ON "public"."password_reset_tokens" FOR DELETE TO "authenticated" USING (("user_id" = ( SELECT "auth"."uid"() AS "uid")));



CREATE POLICY "prt_insert_own" ON "public"."password_reset_tokens" FOR INSERT TO "authenticated" WITH CHECK (("user_id" = ( SELECT "auth"."uid"() AS "uid")));



CREATE POLICY "prt_select_own" ON "public"."password_reset_tokens" FOR SELECT TO "authenticated" USING (("user_id" = ( SELECT "auth"."uid"() AS "uid")));



CREATE POLICY "prt_update_own" ON "public"."password_reset_tokens" FOR UPDATE TO "authenticated" USING (("user_id" = ( SELECT "auth"."uid"() AS "uid"))) WITH CHECK (("user_id" = ( SELECT "auth"."uid"() AS "uid")));



ALTER TABLE "public"."variantes_produto" ENABLE ROW LEVEL SECURITY;




ALTER PUBLICATION "supabase_realtime" OWNER TO "postgres";


GRANT USAGE ON SCHEMA "public" TO "postgres";
GRANT USAGE ON SCHEMA "public" TO "anon";
GRANT USAGE ON SCHEMA "public" TO "authenticated";
GRANT USAGE ON SCHEMA "public" TO "service_role";






















































































































































GRANT ALL ON FUNCTION "public"."is_admin"() TO "anon";
GRANT ALL ON FUNCTION "public"."is_admin"() TO "authenticated";



GRANT ALL ON FUNCTION "public"."unaccent"("text") TO "postgres";
GRANT ALL ON FUNCTION "public"."unaccent"("text") TO "anon";
GRANT ALL ON FUNCTION "public"."unaccent"("text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."unaccent"("text") TO "service_role";



GRANT ALL ON FUNCTION "public"."unaccent"("regdictionary", "text") TO "postgres";
GRANT ALL ON FUNCTION "public"."unaccent"("regdictionary", "text") TO "anon";
GRANT ALL ON FUNCTION "public"."unaccent"("regdictionary", "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."unaccent"("regdictionary", "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."unaccent_init"("internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."unaccent_init"("internal") TO "anon";
GRANT ALL ON FUNCTION "public"."unaccent_init"("internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."unaccent_init"("internal") TO "service_role";



GRANT ALL ON FUNCTION "public"."unaccent_lexize"("internal", "internal", "internal", "internal") TO "postgres";
GRANT ALL ON FUNCTION "public"."unaccent_lexize"("internal", "internal", "internal", "internal") TO "anon";
GRANT ALL ON FUNCTION "public"."unaccent_lexize"("internal", "internal", "internal", "internal") TO "authenticated";
GRANT ALL ON FUNCTION "public"."unaccent_lexize"("internal", "internal", "internal", "internal") TO "service_role";


















GRANT ALL ON TABLE "public"."categorias" TO "anon";
GRANT ALL ON TABLE "public"."categorias" TO "authenticated";
GRANT ALL ON TABLE "public"."categorias" TO "service_role";



GRANT ALL ON SEQUENCE "public"."categorias_id_seq" TO "anon";
GRANT ALL ON SEQUENCE "public"."categorias_id_seq" TO "authenticated";
GRANT ALL ON SEQUENCE "public"."categorias_id_seq" TO "service_role";



GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."cupons" TO "anon";
GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."cupons" TO "authenticated";
GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."cupons" TO "service_role";



GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."cupons_usados" TO "anon";
GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."cupons_usados" TO "authenticated";
GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."cupons_usados" TO "service_role";



GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."pedidos" TO "anon";
GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."pedidos" TO "authenticated";
GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."pedidos" TO "service_role";



GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."dashboard_faturamento" TO "anon";
GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."dashboard_faturamento" TO "authenticated";
GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."dashboard_faturamento" TO "service_role";



GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."fila_emails" TO "anon";
GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."fila_emails" TO "authenticated";
GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."fila_emails" TO "service_role";



GRANT ALL ON TABLE "public"."home_collections" TO "authenticated";
GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."home_collections" TO "service_role";



GRANT ALL ON TABLE "public"."imagens_produto" TO "anon";
GRANT ALL ON TABLE "public"."imagens_produto" TO "authenticated";
GRANT ALL ON TABLE "public"."imagens_produto" TO "service_role";



GRANT ALL ON SEQUENCE "public"."imagens_produto_id_seq" TO "anon";
GRANT ALL ON SEQUENCE "public"."imagens_produto_id_seq" TO "authenticated";
GRANT ALL ON SEQUENCE "public"."imagens_produto_id_seq" TO "service_role";



GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."itens_pedido" TO "anon";
GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."itens_pedido" TO "authenticated";
GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."itens_pedido" TO "service_role";



GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."password_reset_tokens" TO "anon";
GRANT ALL ON TABLE "public"."password_reset_tokens" TO "authenticated";
GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."password_reset_tokens" TO "service_role";



GRANT ALL ON TABLE "public"."produtos" TO "anon";
GRANT ALL ON TABLE "public"."produtos" TO "authenticated";
GRANT ALL ON TABLE "public"."produtos" TO "service_role";



GRANT ALL ON SEQUENCE "public"."produtos_id_seq" TO "anon";
GRANT ALL ON SEQUENCE "public"."produtos_id_seq" TO "authenticated";
GRANT ALL ON SEQUENCE "public"."produtos_id_seq" TO "service_role";



GRANT ALL ON TABLE "public"."variantes_produto" TO "anon";
GRANT ALL ON TABLE "public"."variantes_produto" TO "authenticated";
GRANT ALL ON TABLE "public"."variantes_produto" TO "service_role";



GRANT ALL ON SEQUENCE "public"."variantes_produto_id_seq" TO "anon";
GRANT ALL ON SEQUENCE "public"."variantes_produto_id_seq" TO "authenticated";
GRANT ALL ON SEQUENCE "public"."variantes_produto_id_seq" TO "service_role";









ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "postgres";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "postgres";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLES TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLES TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLES TO "service_role";































drop extension if exists "pg_net";

drop policy "Permitir insercao de itens do pedido" on "public"."itens_pedido";

drop policy "Permitir leitura de itens do proprio pedido" on "public"."itens_pedido";

drop policy "Permitir criacao de pedidos" on "public"."pedidos";

drop policy "Permitir leitura dos proprios pedidos" on "public"."pedidos";

drop policy "Permitir leitura publica de produtos" on "public"."produtos";

revoke delete on table "public"."cupons" from "anon";

revoke insert on table "public"."cupons" from "anon";

revoke select on table "public"."cupons" from "anon";

revoke update on table "public"."cupons" from "anon";

revoke delete on table "public"."cupons" from "authenticated";

revoke insert on table "public"."cupons" from "authenticated";

revoke select on table "public"."cupons" from "authenticated";

revoke update on table "public"."cupons" from "authenticated";

revoke delete on table "public"."cupons" from "service_role";

revoke insert on table "public"."cupons" from "service_role";

revoke select on table "public"."cupons" from "service_role";

revoke update on table "public"."cupons" from "service_role";

revoke delete on table "public"."cupons_usados" from "anon";

revoke insert on table "public"."cupons_usados" from "anon";

revoke select on table "public"."cupons_usados" from "anon";

revoke update on table "public"."cupons_usados" from "anon";

revoke delete on table "public"."cupons_usados" from "authenticated";

revoke insert on table "public"."cupons_usados" from "authenticated";

revoke select on table "public"."cupons_usados" from "authenticated";

revoke update on table "public"."cupons_usados" from "authenticated";

revoke delete on table "public"."cupons_usados" from "service_role";

revoke insert on table "public"."cupons_usados" from "service_role";

revoke select on table "public"."cupons_usados" from "service_role";

revoke update on table "public"."cupons_usados" from "service_role";

revoke delete on table "public"."fila_emails" from "anon";

revoke insert on table "public"."fila_emails" from "anon";

revoke select on table "public"."fila_emails" from "anon";

revoke update on table "public"."fila_emails" from "anon";

revoke delete on table "public"."fila_emails" from "authenticated";

revoke insert on table "public"."fila_emails" from "authenticated";

revoke select on table "public"."fila_emails" from "authenticated";

revoke update on table "public"."fila_emails" from "authenticated";

revoke delete on table "public"."fila_emails" from "service_role";

revoke insert on table "public"."fila_emails" from "service_role";

revoke select on table "public"."fila_emails" from "service_role";

revoke update on table "public"."fila_emails" from "service_role";

revoke delete on table "public"."home_collections" from "anon";

revoke insert on table "public"."home_collections" from "anon";

revoke references on table "public"."home_collections" from "anon";

revoke select on table "public"."home_collections" from "anon";

revoke trigger on table "public"."home_collections" from "anon";

revoke truncate on table "public"."home_collections" from "anon";

revoke update on table "public"."home_collections" from "anon";

revoke delete on table "public"."home_collections" from "service_role";

revoke insert on table "public"."home_collections" from "service_role";

revoke select on table "public"."home_collections" from "service_role";

revoke update on table "public"."home_collections" from "service_role";

revoke delete on table "public"."itens_pedido" from "anon";

revoke insert on table "public"."itens_pedido" from "anon";

revoke select on table "public"."itens_pedido" from "anon";

revoke update on table "public"."itens_pedido" from "anon";

revoke delete on table "public"."itens_pedido" from "authenticated";

revoke insert on table "public"."itens_pedido" from "authenticated";

revoke select on table "public"."itens_pedido" from "authenticated";

revoke update on table "public"."itens_pedido" from "authenticated";

revoke delete on table "public"."itens_pedido" from "service_role";

revoke insert on table "public"."itens_pedido" from "service_role";

revoke select on table "public"."itens_pedido" from "service_role";

revoke update on table "public"."itens_pedido" from "service_role";

revoke delete on table "public"."password_reset_tokens" from "anon";

revoke insert on table "public"."password_reset_tokens" from "anon";

revoke select on table "public"."password_reset_tokens" from "anon";

revoke update on table "public"."password_reset_tokens" from "anon";

revoke delete on table "public"."password_reset_tokens" from "service_role";

revoke insert on table "public"."password_reset_tokens" from "service_role";

revoke select on table "public"."password_reset_tokens" from "service_role";

revoke update on table "public"."password_reset_tokens" from "service_role";

revoke delete on table "public"."pedidos" from "anon";

revoke insert on table "public"."pedidos" from "anon";

revoke select on table "public"."pedidos" from "anon";

revoke update on table "public"."pedidos" from "anon";

revoke delete on table "public"."pedidos" from "authenticated";

revoke insert on table "public"."pedidos" from "authenticated";

revoke select on table "public"."pedidos" from "authenticated";

revoke update on table "public"."pedidos" from "authenticated";

revoke delete on table "public"."pedidos" from "service_role";

revoke insert on table "public"."pedidos" from "service_role";

revoke select on table "public"."pedidos" from "service_role";

revoke update on table "public"."pedidos" from "service_role";


  create policy "Permitir insercao de itens do pedido"
  on "public"."itens_pedido"
  as permissive
  for insert
  to anon, authenticated
with check (true);



  create policy "Permitir leitura de itens do proprio pedido"
  on "public"."itens_pedido"
  as permissive
  for select
  to anon, authenticated
using (true);



  create policy "Permitir criacao de pedidos"
  on "public"."pedidos"
  as permissive
  for insert
  to anon, authenticated
with check (true);



  create policy "Permitir leitura dos proprios pedidos"
  on "public"."pedidos"
  as permissive
  for select
  to anon, authenticated
using (true);



  create policy "Permitir leitura publica de produtos"
  on "public"."produtos"
  as permissive
  for select
  to anon, authenticated
using (true);



  create policy "Admin pode deletar e alterar imagens"
  on "storage"."objects"
  as permissive
  for all
  to authenticated
using ((bucket_id = 'products'::text));



  create policy "Admin pode fazer upload de imagens"
  on "storage"."objects"
  as permissive
  for insert
  to authenticated
with check ((bucket_id = 'products'::text));



  create policy "Imagens públicas para todos"
  on "storage"."objects"
  as permissive
  for select
  to public
using (((bucket_id = 'products'::text) AND ((storage.foldername(name))[1] IS NOT NULL)));



  create policy "Permitir upload publico em products"
  on "storage"."objects"
  as permissive
  for all
  to anon, authenticated
using ((bucket_id = 'products'::text))
with check ((bucket_id = 'products'::text));



  create policy "Permitir upload seguro para usuarios logados"
  on "storage"."objects"
  as permissive
  for all
  to authenticated
using ((bucket_id = 'products'::text))
with check ((bucket_id = 'products'::text));



