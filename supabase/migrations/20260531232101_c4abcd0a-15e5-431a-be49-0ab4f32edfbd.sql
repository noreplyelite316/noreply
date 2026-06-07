
-- CLIENTES
CREATE TABLE public.clientes (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  nome_completo TEXT,
  email TEXT,
  telefone TEXT,
  criado_em TIMESTAMPTZ NOT NULL DEFAULT now()
);
GRANT SELECT, INSERT, UPDATE ON public.clientes TO authenticated;
GRANT ALL ON public.clientes TO service_role;
ALTER TABLE public.clientes ENABLE ROW LEVEL SECURITY;
CREATE POLICY "clientes_self_select" ON public.clientes FOR SELECT TO authenticated USING (id = auth.uid() OR public.has_role(auth.uid(),'admin'));
CREATE POLICY "clientes_self_upsert" ON public.clientes FOR INSERT TO authenticated WITH CHECK (id = auth.uid());
CREATE POLICY "clientes_self_update" ON public.clientes FOR UPDATE TO authenticated USING (id = auth.uid() OR public.has_role(auth.uid(),'admin'));
CREATE POLICY "clientes_admin_delete" ON public.clientes FOR DELETE TO authenticated USING (public.has_role(auth.uid(),'admin'));

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  INSERT INTO public.clientes (id, email, nome_completo)
  VALUES (NEW.id, NEW.email, COALESCE(NEW.raw_user_meta_data->>'nome_completo', NEW.email))
  ON CONFLICT (id) DO NOTHING;
  INSERT INTO public.user_roles (user_id, role) VALUES (NEW.id, 'cliente') ON CONFLICT DO NOTHING;
  RETURN NEW;
END; $$;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ENDERECOS
CREATE TABLE public.enderecos (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  cliente_id UUID NOT NULL REFERENCES public.clientes(id) ON DELETE CASCADE,
  cep TEXT NOT NULL,
  rua TEXT NOT NULL,
  numero TEXT,
  complemento TEXT,
  bairro TEXT,
  cidade TEXT,
  estado TEXT,
  criado_em TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_enderecos_cliente ON public.enderecos(cliente_id);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.enderecos TO authenticated;
GRANT ALL ON public.enderecos TO service_role;
ALTER TABLE public.enderecos ENABLE ROW LEVEL SECURITY;
CREATE POLICY "enderecos_self_all" ON public.enderecos FOR ALL TO authenticated USING (cliente_id = auth.uid() OR public.has_role(auth.uid(),'admin')) WITH CHECK (cliente_id = auth.uid() OR public.has_role(auth.uid(),'admin'));

-- PEDIDOS
CREATE TABLE public.pedidos (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  numero SERIAL UNIQUE,
  cliente_id UUID REFERENCES public.clientes(id) ON DELETE SET NULL,
  endereco_id UUID REFERENCES public.enderecos(id) ON DELETE SET NULL,
  subtotal NUMERIC(10,2) NOT NULL DEFAULT 0,
  frete NUMERIC(10,2) NOT NULL DEFAULT 0,
  desconto NUMERIC(10,2) NOT NULL DEFAULT 0,
  total NUMERIC(10,2) NOT NULL DEFAULT 0,
  cupom_codigo TEXT,
  frete_tipo TEXT,
  metodo_pagamento TEXT,
  status TEXT NOT NULL DEFAULT 'pendente' CHECK (status IN ('pendente','pago','em_separacao','enviado','entregue','cancelado')),
  codigo_rastreio TEXT,
  carrinho_abandonado BOOLEAN NOT NULL DEFAULT true,
  email_contato TEXT,
  telefone_contato TEXT,
  nome_contato TEXT,
  criado_em TIMESTAMPTZ NOT NULL DEFAULT now(),
  atualizado_em TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_pedidos_cliente ON public.pedidos(cliente_id);
CREATE INDEX idx_pedidos_status ON public.pedidos(status);
CREATE INDEX idx_pedidos_abandono ON public.pedidos(carrinho_abandonado);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.pedidos TO authenticated;
GRANT INSERT ON public.pedidos TO anon;
GRANT ALL ON public.pedidos TO service_role;
ALTER TABLE public.pedidos ENABLE ROW LEVEL SECURITY;
CREATE POLICY "pedidos_self_select" ON public.pedidos FOR SELECT TO authenticated USING (cliente_id = auth.uid() OR public.has_role(auth.uid(),'admin'));
CREATE POLICY "pedidos_insert_any" ON public.pedidos FOR INSERT TO authenticated, anon WITH CHECK (true);
CREATE POLICY "pedidos_self_update" ON public.pedidos FOR UPDATE TO authenticated USING (cliente_id = auth.uid() OR public.has_role(auth.uid(),'admin')) WITH CHECK (cliente_id = auth.uid() OR public.has_role(auth.uid(),'admin'));
CREATE POLICY "pedidos_admin_delete" ON public.pedidos FOR DELETE TO authenticated USING (public.has_role(auth.uid(),'admin'));

-- ITENS PEDIDO
CREATE TABLE public.itens_pedido (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  pedido_id UUID NOT NULL REFERENCES public.pedidos(id) ON DELETE CASCADE,
  produto_id UUID REFERENCES public.produtos(id) ON DELETE SET NULL,
  variante_id UUID REFERENCES public.variantes_produto(id) ON DELETE SET NULL,
  nome_produto TEXT NOT NULL,
  comprimento TEXT,
  quantidade INT NOT NULL DEFAULT 1,
  preco_unit NUMERIC(10,2) NOT NULL,
  criado_em TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_itens_pedido ON public.itens_pedido(pedido_id);
GRANT SELECT, INSERT ON public.itens_pedido TO authenticated, anon;
GRANT ALL ON public.itens_pedido TO service_role;
ALTER TABLE public.itens_pedido ENABLE ROW LEVEL SECURITY;
CREATE POLICY "itens_via_pedido_select" ON public.itens_pedido FOR SELECT TO authenticated USING (
  EXISTS (SELECT 1 FROM public.pedidos p WHERE p.id = pedido_id AND (p.cliente_id = auth.uid() OR public.has_role(auth.uid(),'admin')))
);
CREATE POLICY "itens_insert_any" ON public.itens_pedido FOR INSERT TO authenticated, anon WITH CHECK (true);
CREATE POLICY "itens_admin_all" ON public.itens_pedido FOR ALL TO authenticated USING (public.has_role(auth.uid(),'admin')) WITH CHECK (public.has_role(auth.uid(),'admin'));

-- FILA DE E-MAILS
CREATE TABLE public.fila_emails (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  destinatario TEXT NOT NULL,
  assunto TEXT NOT NULL,
  corpo_html TEXT NOT NULL,
  enviado BOOLEAN NOT NULL DEFAULT false,
  criado_em TIMESTAMPTZ NOT NULL DEFAULT now(),
  enviado_em TIMESTAMPTZ
);
GRANT SELECT ON public.fila_emails TO authenticated;
GRANT ALL ON public.fila_emails TO service_role;
ALTER TABLE public.fila_emails ENABLE ROW LEVEL SECURITY;
CREATE POLICY "fila_admin_all" ON public.fila_emails FOR ALL TO authenticated USING (public.has_role(auth.uid(),'admin')) WITH CHECK (public.has_role(auth.uid(),'admin'));

-- STORAGE BUCKET
INSERT INTO storage.buckets (id, name, public) VALUES ('produtos-bucket', 'produtos-bucket', true)
ON CONFLICT (id) DO NOTHING;

CREATE POLICY "produtos_bucket_public_read" ON storage.objects FOR SELECT TO anon, authenticated USING (bucket_id = 'produtos-bucket');
CREATE POLICY "produtos_bucket_admin_insert" ON storage.objects FOR INSERT TO authenticated WITH CHECK (bucket_id = 'produtos-bucket' AND public.has_role(auth.uid(),'admin'));
CREATE POLICY "produtos_bucket_admin_update" ON storage.objects FOR UPDATE TO authenticated USING (bucket_id = 'produtos-bucket' AND public.has_role(auth.uid(),'admin'));
CREATE POLICY "produtos_bucket_admin_delete" ON storage.objects FOR DELETE TO authenticated USING (bucket_id = 'produtos-bucket' AND public.has_role(auth.uid(),'admin'));

-- TRIGGER pedido status / cancelar
CREATE OR REPLACE FUNCTION public.handle_pedido_cancelado()
RETURNS TRIGGER LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  status_label text;
  assunto_email text;
BEGIN
  IF NEW.status = 'cancelado' AND OLD.status <> 'cancelado' THEN
    UPDATE public.variantes_produto v
    SET estoque = estoque + i.quantidade
    FROM public.itens_pedido i
    WHERE i.pedido_id = NEW.id AND i.variante_id = v.id;
  END IF;

  IF OLD.status IS DISTINCT FROM NEW.status AND NEW.email_contato IS NOT NULL THEN
    status_label := CASE NEW.status
      WHEN 'pendente' THEN 'Pedido pendente'
      WHEN 'pago' THEN 'Pagamento aprovado'
      WHEN 'em_separacao' THEN 'Pedido em separação'
      WHEN 'enviado' THEN 'Pedido enviado'
      WHEN 'entregue' THEN 'Pedido entregue'
      WHEN 'cancelado' THEN 'Compra cancelada'
      ELSE NEW.status
    END;
    assunto_email := CASE NEW.status
      WHEN 'enviado' THEN 'Seu pedido da ELITE316 foi enviado'
      WHEN 'pago' THEN 'Pagamento aprovado — ELITE316'
      WHEN 'cancelado' THEN 'Atualização do seu pedido ELITE316'
      ELSE 'Status do seu pedido ELITE316 atualizado'
    END;
    INSERT INTO public.fila_emails (destinatario, assunto, corpo_html)
    VALUES (
      NEW.email_contato, assunto_email,
      '<div style="background:#0a0a0a;color:#e5e5e5;padding:32px;font-family:Arial,sans-serif"><h1 style="color:#c9a84c">' || status_label || '</h1><p>Olá, <strong>' || COALESCE(NEW.nome_contato,'cliente') || '</strong>!</p><p>Pedido #' || NEW.numero || ' — Total R$ ' || NEW.total || '</p></div>'
    );
  END IF;
  NEW.atualizado_em := now();
  RETURN NEW;
END; $$;

CREATE TRIGGER trg_pedido_status
  BEFORE UPDATE ON public.pedidos
  FOR EACH ROW EXECUTE FUNCTION public.handle_pedido_cancelado();

-- Cria usuário admin robert_wps@hotmail.com / Kekas3008*
DO $$
DECLARE
  new_user_id uuid := gen_random_uuid();
BEGIN
  INSERT INTO auth.users (
    instance_id, id, aud, role, email, encrypted_password,
    email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
    created_at, updated_at, confirmation_token, email_change,
    email_change_token_new, recovery_token
  ) VALUES (
    '00000000-0000-0000-0000-000000000000', new_user_id,
    'authenticated','authenticated','robert_wps@hotmail.com',
    crypt('Kekas3008*', gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"nome_completo":"Robert Admin"}'::jsonb,
    now(), now(), '', '', '', ''
  );
  INSERT INTO auth.identities (id, user_id, identity_data, provider, provider_id, last_sign_in_at, created_at, updated_at)
  VALUES (gen_random_uuid(), new_user_id, format('{"sub":"%s","email":"%s"}', new_user_id, 'robert_wps@hotmail.com')::jsonb, 'email', new_user_id::text, now(), now(), now());
  INSERT INTO public.user_roles (user_id, role) VALUES (new_user_id, 'admin') ON CONFLICT DO NOTHING;
END $$;
