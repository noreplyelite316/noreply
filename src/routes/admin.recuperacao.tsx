import { createFileRoute, Link } from "@tanstack/react-router";
import { useEffect, useMemo, useState } from "react";
import { supabase } from "@/integrations/supabase/client";
import { Card } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Loader2, ArrowLeft, MessageCircle } from "lucide-react";
import { brl } from "@/lib/format";
import { Bar, BarChart, CartesianGrid, Cell, Legend, Pie, PieChart, ResponsiveContainer, Tooltip, XAxis, YAxis } from "recharts";

export const Route = createFileRoute("/admin/recuperacao")({
  component: AdminRecuperacao,
});

type RecoverySource = "email_automatico" | "email_manual" | "whatsapp" | "popup" | "outros";

type RecoveryRow = {
  name: string;
  value: number;
  label: string;
  color: string;
};

type SourceData = {
  recuperacao_origem: string | null;
  total: number;
};

const SOURCE_LABELS: Record<RecoverySource, string> = {
  email_automatico: "E-mail Automático",
  email_manual: "E-mail Manual",
  whatsapp: "WhatsApp",
  popup: "Pop-up",
  outros: "Outros",
};

const SOURCE_COLORS: Record<RecoverySource, string> = {
  email_automatico: "#38bdf8",
  email_manual: "#818cf8",
  whatsapp: "#22c55e",
  popup: "#f59e0b",
  outros: "#64748b",
};

function AdminRecuperacao() {
  const [loading, setLoading] = useState(true);
  const [sourceData, setSourceData] = useState<RecoveryRow[]>([]);
  const [faturamentoRecuperado, setFaturamentoRecuperado] = useState(0);
  const [carrinhosPendentes, setCarrinhosPendentes] = useState(0);
  const [emailsAutomáticos, setEmailsAutomáticos] = useState(0);

  useEffect(() => {
    let canceled = false;
    const load = async () => {
      setLoading(true);
      try {
        const inicioMes = new Date();
        inicioMes.setDate(1);
        inicioMes.setHours(0, 0, 0, 0);

        const [recoveredRes, pendingRes, autoRes] = await Promise.all([
          supabase
            .from("pedidos")
            .select("recuperacao_origem, total")
            .not("recuperacao_origem", "is", null)
            .gte("recuperado_em", inicioMes.toISOString()),
          supabase
            .from("pedidos")
            .select("id", { count: "exact", head: true })
            .eq("carrinho_abandonado", true)
            .eq("status", "pendente"),
          supabase
            .from("pedidos")
            .select("id", { count: "exact", head: true })
            .eq("abandoned_email_sent", true),
        ]);

        if (!canceled) {
          const recoveredRows = recoveredRes.data ?? [];
          const totalsBySource = recoveredRows.reduce<Record<RecoverySource, number>>((acc, row) => {
            const key = (row.recuperacao_origem as RecoverySource) || "outros";
            acc[key] = (acc[key] ?? 0) + Number(row.total ?? 0);
            return acc;
          }, {
            email_automatico: 0,
            email_manual: 0,
            whatsapp: 0,
            popup: 0,
            outros: 0,
          });

          const rows: RecoveryRow[] = (Object.keys(totalsBySource) as RecoverySource[])
            .map((key) => ({
              name: key,
              value: totalsBySource[key] ?? 0,
              label: SOURCE_LABELS[key],
              color: SOURCE_COLORS[key],
            }))
            .filter((item) => item.value > 0);

          setSourceData(rows.length ? rows : [{ name: "outros", label: SOURCE_LABELS.outros, value: 0, color: SOURCE_COLORS.outros }]);
          setFaturamentoRecuperado(
            recoveredRows.reduce((sum, row) => sum + Number(row.total ?? 0), 0),
          );
          setCarrinhosPendentes(pendingRes.count ?? 0);
          setEmailsAutomáticos(autoRes.count ?? 0);
        }
      } catch (err) {
        console.error("[admin/recuperacao] erro ao carregar métricas", err);
      } finally {
        if (!canceled) setLoading(false);
      }
    };
    void load();
    return () => {
      canceled = true;
    };
  }, []);

  const chartData = useMemo(() => sourceData.map((item) => ({ ...item })), [sourceData]);

  const [abandonedCarts, setAbandonedCarts] = useState<any[]>([]);
  const [cartsLoading, setCartsLoading] = useState(true);

  useEffect(() => {
    let cancelled = false;
    const loadCarts = async () => {
      setCartsLoading(true);
      try {
        const { data } = await supabase
          .from("pedidos")
          .select("id, nome_contato, email_contato, telefone_contato, total, criado_em, cart_url")
          .eq("carrinho_abandonado", true)
          .eq("status", "pendente")
          .order("criado_em", { ascending: false })
          .limit(200);
        if (!cancelled) setAbandonedCarts(data ?? []);
      } catch (err) {
        console.error("erro ao carregar carrinhos abandonados", err);
      } finally {
        if (!cancelled) setCartsLoading(false);
      }
    };
    void loadCarts();
    return () => { cancelled = true; };
  }, []);

  function normalizePhone(phone?: string | null) {
    if (!phone) return null;
    const digits = phone.replace(/\D/g, "");
    if (!digits) return null;
    return digits.startsWith("55") ? digits : `55${digits}`;
  }

  function whatsappHref(name: string | null | undefined, phone: string | null | undefined, cartUrl?: string | null) {
    const phoneDigits = normalizePhone(phone);
    if (!phoneDigits) return null;
    const displayName = name && name.trim() ? name.trim() : "Convidado";
    const url = cartUrl || "https://" + window.location.host;
    const message = `Oi, ${displayName}! Tudo certo? ⏳

Estou passando para te dar um aviso rápido: os itens que você deixou no carrinho da ELITE 316 estão com o estoque super limitado hoje e restam pouquíssimas unidades.

Como você já tinha demonstrado interesse, decidi te mandar essa mensagem para você não perder os seus produtos.

O seu carrinho ainda está reservado, mas por pouco tempo. Clique aqui para garantir o seu:
🔗 ${url}`;
    return `https://wa.me/${phoneDigits}?text=${encodeURIComponent(message)}`;
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-col gap-4 md:flex-row md:items-end md:justify-between">
        <div>
          <h1 className="font-display text-3xl text-white">Recuperação de Vendas</h1>
          <p className="text-sm text-slate-400">
            Analise as receitas recuperadas e as ações que estão impulsionando a volta dos
            carrinhos.
          </p>
        </div>
        <Link to="/admin">
          <Button size="sm" variant="outline" className="border-slate-700 text-slate-200 hover:bg-slate-800">
            <ArrowLeft className="mr-2 size-4" /> Voltar para o painel
          </Button>
        </Link>
      </div>

      {loading ? (
        <Card className="flex items-center justify-center p-12 border-slate-800 bg-slate-900">
          <Loader2 className="size-6 animate-spin text-indigo-400" />
        </Card>
      ) : (
        <div className="grid gap-4 xl:grid-cols-[1.4fr_0.9fr]">
          <div className="space-y-4">
            <div className="grid gap-4 sm:grid-cols-2">
              <Card className="border-slate-800 bg-slate-900 p-5">
                <p className="text-xs uppercase tracking-[0.28em] text-slate-500">Faturamento recuperado</p>
                <p className="mt-4 text-3xl font-display text-white">{brl(faturamentoRecuperado)}</p>
                <p className="mt-2 text-sm text-slate-400">Receita de carrinhos abandonados recuperados neste mês.</p>
              </Card>
              <Card className="border-slate-800 bg-slate-900 p-5">
                <p className="text-xs uppercase tracking-[0.28em] text-slate-500">Carrinhos pendentes</p>
                <p className="mt-4 text-3xl font-display text-white">{carrinhosPendentes.toLocaleString("pt-BR")}</p>
                <p className="mt-2 text-sm text-slate-400">Quantidade de carrinhos abandonados ainda aguardando ação.</p>
              </Card>
            </div>

            <Card className="border-slate-800 bg-slate-900 p-5">
              <div className="flex items-center justify-between gap-4">
                <div>
                  <p className="text-xs uppercase tracking-[0.28em] text-slate-500">Canal de recuperação</p>
                  <h2 className="mt-2 text-xl font-semibold text-white">Receita por origem</h2>
                </div>
                <div className="rounded-full bg-slate-800 px-3 py-1 text-xs text-slate-300">
                  {sourceData.reduce((sum, item) => sum + item.value, 0) > 0
                    ? sourceData.length
                    : 0}{" "}
                  canais ativos
                </div>
              </div>
              <div className="mt-6 h-[320px]">
                <ResponsiveContainer width="100%" height="100%">
                  <BarChart data={chartData} margin={{ top: 20, right: 16, left: -8, bottom: 0 }}>
                    <CartesianGrid stroke="#334155" strokeDasharray="3 3" />
                    <XAxis dataKey="label" tick={{ fill: "#94a3b8", fontSize: 12 }} />
                    <YAxis tick={{ fill: "#94a3b8", fontSize: 12 }} />
                    <Tooltip formatter={(value: number) => brl(value)} />
                    <Legend wrapperStyle={{ color: "#cbd5e1" }} />
                    <Bar dataKey="value" name="Receita" fill="#6366f1" radius={[10, 10, 0, 0]}>
                      {chartData.map((entry) => (
                        <Cell key={entry.name} fill={entry.color} />
                      ))}
                    </Bar>
                  </BarChart>
                </ResponsiveContainer>
              </div>
            </Card>
          </div>

          <div className="space-y-4">
            <Card className="border-slate-800 bg-slate-900 p-5">
              <div className="flex items-center gap-3">
                <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-slate-800 text-sky-300">
                  <MessageCircle className="size-5" />
                </div>
                <div>
                  <p className="text-xs uppercase tracking-[0.28em] text-slate-500">E-mails automáticos</p>
                  <p className="mt-2 text-3xl font-display text-white">{emailsAutomáticos.toLocaleString("pt-BR")}</p>
                </div>
              </div>
              <p className="mt-4 text-sm text-slate-400">Total de recuperações com e-mail automático pesquisadas na base.</p>
            </Card>

            <Card className="border-slate-800 bg-slate-900 p-5">
              <p className="text-xs uppercase tracking-[0.28em] text-slate-500">Distribuição</p>
              <h2 className="mt-2 text-xl font-semibold text-white">Origem das oportunidades</h2>
              <div className="mt-6 h-[320px]">
                <ResponsiveContainer width="100%" height="100%">
                  <PieChart>
                    <Pie
                      data={chartData}
                      dataKey="value"
                      nameKey="label"
                      cx="50%"
                      cy="50%"
                      outerRadius={100}
                      innerRadius={52}
                      paddingAngle={3}
                    >
                      {chartData.map((entry) => (
                        <Cell key={entry.name} fill={entry.color} />
                      ))}
                    </Pie>
                    <Tooltip formatter={(value: number) => brl(value)} />
                  </PieChart>
                </ResponsiveContainer>
              </div>
            </Card>
          </div>
        </div>
      )}

      <Card className="mt-8 bg-[#111827] rounded-lg p-6 border border-gray-800 text-white">
        <p className="text-xs uppercase tracking-[0.28em] text-slate-500">Carrinhos Abandonados Pendentes</p>
        <h2 className="mt-2 text-xl font-semibold text-white">🛒 Carrinhos Abandonados Pendentes</h2>

        {cartsLoading ? (
          <div className="py-8 text-center text-gray-400">Carregando carrinhos...</div>
        ) : (
          <div className="overflow-x-auto mt-4">
            <table className="w-full text-left border-collapse text-sm">
              <thead>
                <tr className="border-b border-gray-800 text-gray-400 text-sm">
                  <th className="pb-3 font-medium">Cliente</th>
                  <th className="pb-3 font-medium">Contato</th>
                  <th className="pb-3 font-medium">Total do Carrinho</th>
                  <th className="pb-3 font-medium">Data/Hora</th>
                  <th className="pb-3 font-medium text-center">Ação de Recuperação</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-800 text-sm">
                {abandonedCarts.length === 0 && (
                  <tr>
                    <td colSpan={5} className="py-8 text-center text-gray-400">Nenhum carrinho pendente</td>
                  </tr>
                )}
                {abandonedCarts.map((c) => {
                  const name = c.nome_contato && c.nome_contato.trim() ? c.nome_contato : "Convidado";
                  const wa = whatsappHref(c.nome_contato, c.telefone_contato, c.cart_url);
                  return (
                    <tr key={c.id} className="hover:bg-gray-900/50 transition">
                      <td className="py-4 font-medium align-top">{name}</td>
                      <td className="py-4 text-gray-300 align-top">
                        {c.email_contato && <div>{c.email_contato}</div>}
                        {c.telefone_contato && <div>{c.telefone_contato}</div>}
                      </td>
                      <td className="py-4 text-emerald-400 font-semibold align-top">{brl(c.total)}</td>
                      <td className="py-4 text-gray-400 align-top">{new Date(c.criado_em).toLocaleString("pt-BR")}</td>
                      <td className="py-4 text-center align-top">
                        {wa ? (
                          <a
                            href={wa}
                            target="_blank"
                            rel="noopener noreferrer"
                            className="inline-flex items-center justify-center gap-2 bg-emerald-600 hover:bg-emerald-500 text-white font-medium px-4 py-2 rounded transition"
                            aria-label={`Enviar WhatsApp para ${name}`}
                          >
                            <svg className="w-5 h-5" fill="currentColor" viewBox="0 0 24 24" aria-hidden="true">
                              <path d="M.057 24l1.687-6.163c-1.041-1.804-1.588-3.849-1.587-5.946C.06 5.348 5.397.01 12.008.01c3.202.001 6.212 1.246 8.477 3.514 2.266 2.268 3.507 5.28 3.505 8.484-.004 6.657-5.34 11.997-11.953 11.997-2.005-.001-3.973-.502-5.713-1.457L0 24zm6.59-4.846c1.66.986 3.292 1.503 5.361 1.504 5.573 0 10.108-4.521 10.111-10.082.002-2.694-1.042-5.227-2.942-7.13C17.228 1.544 14.7 .498 12.003 .498c-5.579 0-10.11 4.522-10.113 10.083-.001 2.101.549 4.155 1.593 5.95l-.417 1.523-1.523 4.167 4.23-.111-.123-.074zm11.237-7.616c-.301-.15-1.78-.879-2.056-.979-.275-.1-.475-.15-.675.15-.2.3-.775.979-.95 1.179-.175.2-.35.225-.651.075-.301-.15-1.27-.468-2.42-1.494-.894-.798-1.497-1.783-1.672-2.083-.175-.3-.018-.462.133-.611.135-.134.301-.35.451-.525.15-.175.2-.3.3-.5.1-.2.05-.375-.025-.525-.075-.15-.675-1.625-.925-2.225-.244-.589-.493-.51-.675-.52-.175-.008-.375-.01-.575-.01s-.525.075-.8.375c-.275.3-1.05 1.025-1.05 2.5s1.075 2.9 1.225 3.1c.15.2 2.113 3.227 5.12 4.527.714.31 1.272.495 1.708.634.717.228 1.369.196 1.885.119.575-.085 1.78-.727 2.03-1.43.25-.702.25-1.303.175-1.43-.075-.125-.275-.2-.575-.35z" />
                            </svg>
                            Recuperar pelo Whats
                          </a>
                        ) : (
                          <span className="text-gray-500 text-xs">Sem telefone</span>
                        )}
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
        )}
      </Card>

    </div>
  );
}
