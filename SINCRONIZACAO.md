# 🔄 Sincronização Automática Supabase ↔️ GitHub

Seu projeto agora tem **sincronização automática** entre Supabase e GitHub! 

## 📋 Opções de Sincronização

### 1️⃣ **GitHub Actions** (Recomendado - Automático)
- ✅ Roda automaticamente a cada **30 minutos**
- ✅ Roda automaticamente quando você faz **push**
- ✅ Pode ser disparado manualmente
- 📁 Arquivo: `.github/workflows/sync-supabase.yml`

**Como acessar:**
- Vá em: `https://github.com/noreplyelite316/noreply/actions`
- Veja o workflow "Sincronização Automática Supabase"
- Clique em "Run workflow" para sincronizar manualmente

---

### 2️⃣ **Script Local PowerShell** (Para sincronização contínua local)

**Como usar:**

```powershell
# Abra o terminal PowerShell no projeto e execute:
.\sync-supabase.ps1
```

**O que faz:**
- ✅ Monitora mudanças no Supabase a cada 5 minutos
- ✅ Faz commit automático quando há mudanças
- ✅ Faz push para GitHub automaticamente
- ⚠️ Pressione `Ctrl+C` para parar

**Personalizar intervalo:**
- Abra `sync-supabase.ps1`
- Mude `$SyncInterval = 300` para o tempo desejado (em segundos)
  - 60 = 1 minuto
  - 300 = 5 minutos
  - 1800 = 30 minutos

---

## 🎯 Como Funciona

```
Mudanças no Supabase
        ↓
   Detectadas
        ↓
  Commit Automático
        ↓
   Push para GitHub
        ↓
   ✅ Sincronizado!
```

---

## 📝 Exemplos de Commits Automáticos

```
🔄 Sincronização automática Supabase [07/06/2026 14:30:15]
🔄 Sincronização automática Supabase [07/06/2026 15:00:42]
```

---

## ✨ Dica Pro

Para ainda mais automação, você pode:

1. **Deixar o script PowerShell rodando** em segundo plano
2. **Configurar GitHub Actions** para tarefas mais complexas (tests, deploy, etc)
3. **Combinar ambos** para máxima eficiência

---

## 🚀 Próximas Melhorias

Você pode adicionar ao seu workflow:
- ✅ Testes automáticos
- ✅ Validação de SQL
- ✅ Deploy automático
- ✅ Notificações por email/Slack

Precisa de ajuda? Abra uma issue no GitHub!
