# 🛠️ Guia de Setup Manual — Quiz Crash

Este documento contém o passo a passo de tudo que você precisa fazer **manualmente** para que o projeto funcione completamente, incluindo Supabase (cloud), PostgreSQL, variáveis de ambiente e o esquema do banco.

---

## Índice

1. [Pré-requisitos](#1-pré-requisitos)
2. [Criar Conta no Supabase](#2-criar-conta-no-supabase)
3. [Criar Projeto no Supabase](#3-criar-projeto-no-supabase)
4. [Criar Tabelas no PostgreSQL](#4-criar-tabelas-no-postgresql)
5. [Configurar Autenticação (Auth)](#5-configurar-autenticação-auth)
6. [Adicionar as Chaves no Projeto](#6-adicionar-as-chaves-no-projeto)
7. [Ativar a Inicialização do Supabase](#7-ativar-a-inicialização-do-supabase)
8. [Rodar o Projeto](#8-rodar-o-projeto)
9. [Verificar se Tudo Funcionou](#9-verificar-se-tudo-funcionou)
10. [Solução de Problemas](#10-solução-de-problemas)

---

## 1. Pré-requisitos

Antes de começar, verifique se você tem instalado:

| Item | Versão Mínima | Como Verificar |
|------|---------------|---------------|
| **Flutter** | SDK 3.12+ | `flutter --version` |
| **Dart** | 3.12+ | `dart --version` |
| **Git** | Qualquer | `git --version` |
| **Navegador** | Qualquer | Para acessar o painel do Supabase |

**Não é necessário instalar PostgreSQL localmente.** O Supabase gerencia o banco para você na nuvem.

---

## 2. Criar Conta no Supabase

O Supabase é o provedor de backend que usamos para:
- **Autenticação** (cadastro, login, recuperação de senha)
- **Banco de dados PostgreSQL** (armazenar partidas, perfis, leaderboard)
- **API REST** (comunicação entre o app e o banco)

**Passo a passo:**

1. Acesse [https://supabase.com](https://supabase.com)
2. Clique em **"Start your project"**
3. Escolha um método de login:
   - **GitHub** (recomendado — mais rápido)
   - **Email** (crie uma conta com email + senha)
4. Após o login, você será levado ao dashboard do Supabase

> 💡 **Custo**: O plano gratuito (Free Tier) inclui:
> - 500MB de banco PostgreSQL
> - 50.000 usuários ativos mensais
> - 2GB de bandwidth
> - **Mais que suficiente para este projeto**

---

## 3. Criar Projeto no Supabase

1. No dashboard, clique em **"New project"**
2. Preencha:
   - **Name**: `quiz-crash` (ou o nome que preferir)
   - **Database Password**: Crie uma senha segura e **guarde-a** (você vai precisar)
   - **Region**: Escolha o servidor mais próximo de você (ex: `South America (São Paulo)` se disponível, ou `US East`)
   - **Pricing Plan**: `Free Tier`
3. Clique em **"Create new project"**
4. Aguarde de 1 a 3 minutos enquanto o projeto é provisionado

---

## 4. Criar Tabelas no PostgreSQL

Após o projeto ser criado, você precisa criar as tabelas no banco.

### 4.1 Acessar o SQL Editor

1. No painel do Supabase, vá para **"SQL Editor"** (menu lateral esquerdo)
2. Clique em **"New query"**
3. Copie e cole o SQL abaixo
4. Clique em **"Run"** (▶️) para executar

### 4.2 Script SQL Completo

Execute este script **exatamente como está** — ele cria todas as tabelas, índices, triggers e políticas de segurança:

```sql
-- ============================================================
-- QUIZ CRASH — Esquema do Banco de Dados (PostgreSQL via Supabase)
-- ============================================================

-- 1. Extensão necessária para UUIDs
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 2. Tabela de perfis (linkada com auth.users do Supabase)
CREATE TABLE public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  nome TEXT NOT NULL CHECK (char_length(nome) >= 2 AND char_length(nome) <= 50),
  email TEXT,
  data_cadastro TIMESTAMPTZ NOT NULL DEFAULT now(),
  avatar_url TEXT,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 3. Trigger: cria perfil automaticamente quando alguém se cadastra
CREATE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, nome, email)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data->>'name', 'Jogador'),
    NEW.email
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- 4. Tabela de partidas
CREATE TABLE public.games (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  player_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  player_name TEXT NOT NULL,
  played_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  duration_seconds INTEGER NOT NULL CHECK (duration_seconds > 0),
  phase_reached INTEGER NOT NULL CHECK (phase_reached BETWEEN 1 AND 5),
  correct_answers INTEGER NOT NULL CHECK (correct_answers >= 0),
  wrong_answers INTEGER NOT NULL CHECK (wrong_answers >= 0),
  score INTEGER NOT NULL CHECK (score >= 0),
  accuracy NUMERIC(5,2) NOT NULL DEFAULT 0
);

-- 5. Índices para performance
CREATE INDEX idx_games_player_id ON public.games(player_id);
CREATE INDEX idx_games_played_at ON public.games(played_at DESC);
CREATE INDEX idx_games_score ON public.games(score DESC);

-- 6. Função para estatísticas do jogador
CREATE FUNCTION public.player_stats(player_uuid UUID)
RETURNS TABLE (
  total_games BIGINT,
  best_score INTEGER,
  average_score NUMERIC,
  best_accuracy NUMERIC,
  average_accuracy NUMERIC,
  best_phase INTEGER,
  total_correct BIGINT,
  total_wrong BIGINT,
  total_time_seconds BIGINT
) AS $$
BEGIN
  RETURN QUERY
  SELECT
    COUNT(*)::BIGINT,
    COALESCE(MAX(g.score), 0),
    COALESCE(ROUND(AVG(g.score), 1), 0),
    COALESCE(MAX(g.accuracy), 0),
    COALESCE(ROUND(AVG(g.accuracy), 1), 0),
    COALESCE(MAX(g.phase_reached), 0),
    COALESCE(SUM(g.correct_answers), 0)::BIGINT,
    COALESCE(SUM(g.wrong_answers), 0)::BIGINT,
    COALESCE(SUM(g.duration_seconds), 0)::BIGINT
  FROM public.games g
  WHERE g.player_id = player_uuid;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 7. View do leaderboard (ranking global)
CREATE VIEW public.leaderboard AS
SELECT
  ROW_NUMBER() OVER (ORDER BY MAX(g.score) DESC) AS rank,
  p.nome AS player_name,
  MAX(g.score) AS best_score,
  COUNT(g.id) AS total_games,
  ROUND(AVG(g.accuracy), 1) AS average_accuracy
FROM public.games g
JOIN public.profiles p ON p.id = g.player_id
GROUP BY p.id, p.nome
ORDER BY best_score DESC;

-- 8. Row-Level Security (RLS) — cada jogador só vê seus próprios dados
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.games ENABLE ROW LEVEL SECURITY;

-- Perfil: apenas o próprio jogador pode ver/editar
CREATE POLICY "player_own_profile" ON public.profiles
  FOR ALL USING (auth.uid() = id);

-- Partidas: jogador pode ver e inserir apenas as suas
CREATE POLICY "player_own_games" ON public.games
  FOR SELECT USING (auth.uid() = player_id);

CREATE POLICY "player_insert_own_games" ON public.games
  FOR INSERT WITH CHECK (auth.uid() = player_id);

-- A view leaderboard é pública (leitura)
GRANT SELECT ON public.leaderboard TO anon, authenticated;
```

### 4.3 Verificar se deu certo

Após executar, você deve ver no **"Table Editor"** (menu lateral) as tabelas:
- `profiles`
- `games`
- `leaderboard` (aparece como view)

---

## 5. Configurar Autenticação (Auth)

1. No menu lateral, vá para **"Authentication"** → **"Providers"**
2. Verifique se **"Email"** está **ativado** (deve estar por padrão)
3. Se quiser permitir login com GitHub, Google ou Apple, ative cada provider e siga as instruções de configuração (requer chaves de API de cada serviço)
4. Vá em **"Authentication"** → **"Settings"**:
   - **"Site URL"**: Coloque a URL do seu app (ex: `http://localhost:8080` para web, ou o domínio de produção)
   - **"Redirect URLs"**: Adicione `http://localhost:8080` (para web local)

---

## 6. Adicionar as Chaves no Projeto

### 6.1 Localizar as chaves

1. No painel do Supabase, vá em **"Project Settings"** (⚙️) → **"API"**
2. Anote os dois valores:
   - **Project URL**: `https://xxxxxxxxxxxx.supabase.co`
   - **anon public key**: `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ...`

### 6.2 Opção A — Usando `--dart-define` (recomendado para testes)

Execute o app passando as chaves como argumento:

```bash
flutter run --dart-define=SUPABASE_URL=https://xxxxxxxxxxxx.supabase.co --dart-define=SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ...
```

No código, as chaves são acessadas via:

```dart
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
```

### 6.3 Opção B — Criar arquivo `env.dart` (simples, mas NÃO versionar)

Crie o arquivo **`lib/env.dart`** com o seguinte conteúdo:

```dart
// ⚠️ ATENÇÃO: Este arquivo contém chaves de API.
// NÃO o adicione ao Git! (já está no .gitignore? Verifique.)

class AppEnv {
  AppEnv._();

  static const String supabaseUrl = 'https://xxxxxxxxxxxx.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ...';
}
```

E no `core/main.dart`, use:

```dart
import 'package:quiz_crash/env.dart' show AppEnv;
// ...
await SupabaseConfig.init(
  supabaseUrl: AppEnv.supabaseUrl,
  publishableKey: AppEnv.supabaseAnonKey,
);
```

**Importante**: Adicione `lib/env.dart` ao `.gitignore`:
```bash
echo "lib/env.dart" >> .gitignore
```

### 6.4 Opção C — `flutter_dotenv` (mais organizado)

1. Adicione ao `pubspec.yaml`:
```yaml
dependencies:
  flutter_dotenv: ^5.2.1
```

2. Crie o arquivo **`.env`** na raiz do projeto:
```env
SUPABASE_URL=https://xxxxxxxxxxxx.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ...
```

3. Adicione `.env` ao `.gitignore`

4. Carregue no `main()`:
```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  await dotenv.load();
  // ...
  await SupabaseConfig.init(
    supabaseUrl: dotenv.env['SUPABASE_URL']!,
    publishableKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );
}
```

> 🏆 **Minha recomendação**: Use a **Opção B** (env.dart) para começar rápido. É simples e não requer pacotes adicionais. Depois migre para a Opção C se quiser mais organização.

---

## 7. Ativar a Inicialização do Supabase

Atualmente o `SupabaseConfig.init()` está **definido mas nunca chamado**. Você precisa adicionar a chamada manualmente.

Edite o arquivo **`lib/core/main.dart`** e adicione:

```dart
import 'package:quiz_crash/data/supabase/supabase_config.dart' show SupabaseConfig;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa Hive (persistência local).
  await HiveConfig.init();

  // ⬇️ ADICIONE AQUI — Inicializa Supabase (autenticação + banco remoto).
  // Descomente e coloque suas chaves:
  // await SupabaseConfig.init(
  //   supabaseUrl: 'https://xxxxxxxxxxxx.supabase.co',
  //   publishableKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ...',
  // );

  // Edge-to-edge...
  // ...resto do código...
}
```

Ou, se estiver usando a **Opção B** (env.dart):

```dart
import 'package:quiz_crash/env.dart' show AppEnv;
import 'package:quiz_crash/data/supabase/supabase_config.dart' show SupabaseConfig;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveConfig.init();
  await SupabaseConfig.init(
    supabaseUrl: AppEnv.supabaseUrl,
    publishableKey: AppEnv.supabaseAnonKey,
  );
  // ...restante do código...
}
```

---

## 8. Rodar o Projeto

### 8.1 Primeiro, verifique se as dependências estão instaladas

```bash
cd quiz_crash
flutter pub get
```

### 8.2 Rodar com análise estática

```bash
flutter analyze
```
✅ Deve mostrar: `No issues found!`

### 8.3 Rodar os testes

```bash
flutter test
```
✅ Deve mostrar: `All tests passed!` (85 testes)

### 8.4 Rodar o app

Se você NÃO configurou o Supabase ainda (apenas Hive local):

```bash
flutter run -d macos
# ou
flutter run -d chrome
```

O app funciona **sem o Supabase** — tudo que depende de remoto (login, leaderboard) vai falhar silenciosamente com fallback local.

Se você **configurou o Supabase** com a Opção A (dart-define):

```bash
flutter run -d macos \
  --dart-define=SUPABASE_URL=https://xxxxxxxxxxxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ...
```

---

## 9. Verificar se Tudo Funcionou

### 9.1 Sem Supabase (modo offline)

| Funcionalidade | Funciona? |
|---------------|-----------|
| Jogar partida | ✅ Sim |
| Pontuação | ✅ Sim |
| Fases | ✅ Sim |
| Game Over com salvamento local | ✅ Sim (Hive) |
| Botão "COMO JOGAR" | ✅ Sim |
| Botão "PERFIL" | ✅ Sim (dados locais) |
| Botão "ENTRAR" | ❌ Não (sem Supabase) |
| Leaderboard remoto | ❌ Não (fallback local) |

### 9.2 Com Supabase (modo online)

| Funcionalidade | Funciona? |
|---------------|-----------|
| Tudo do modo offline | ✅ Sim |
| Cadastro de conta | ✅ Sim (via Supabase Auth) |
| Login | ✅ Sim |
| Recuperação de senha | ✅ Sim |
| Perfil com dados do servidor | ✅ Sim |
| Leaderboard global | ✅ Sim |

### 9.3 Como testar o login manualmente

1. Execute o app com Supabase configurado
2. No menu, clique em **"PERFIL"** → **"Entrar / Criar Conta"**
3. Preencha email + senha + nome e clique em **"Criar Conta"**
4. Verifique no painel do Supabase → **"Authentication"** → **"Users"** se o usuário apareceu
5. Verifique no **"Table Editor"** → **"profiles"** se o perfil foi criado

---

## 10. Solução de Problemas

### O app crasha na inicialização com erro de Hive

```bash
HiveError: Box not found
```

**Causa**: `HiveConfig.init()` não foi chamado antes de usar as boxes.

**Solução**: Verifique se `core/main.dart` chama `await HiveConfig.init()` ANTES de `runApp()`.

---

### Erro "No questions loaded for locale en"

**Causa**: O locale `en` está selecionado mas as perguntas em inglês estão vazias.

**Solução**: O `questions_en.json` já tem 40 perguntas. Verifique se o arquivo está intacto. Se estiver usando o locale `en`, o jogo deve funcionar.

---

### Erro "Supabase not initialized"

```dart
SupabaseError: Supabase instance not initialized
```

**Causa**: Tentou usar Supabase sem chamar `SupabaseConfig.init()`.

**Solução**: 
- Se **não quer** usar Supabase: comente/bloqueie qualquer chamada a `authService` ou `gameResultRepository.getLeaderboard()`
- Se **quer** usar: siga os passos 2 a 7 deste guia

---

### Erro "relation 'profiles' does not exist"

```sql
ERROR:  relation "public.profiles" does not exist
```

**Causa**: O script SQL do passo 4 não foi executado.

**Solução**: Vá no SQL Editor do Supabase e execute o script completo da seção 4.2.

---

### Erro de política RLS

```json
{
  "code": "42501",
  "message": "new row violates row-level security policy"
}
```

**Causa**: O RLS está ativo mas a política de INSERT para a tabela `games` está incorreta.

**Solução**: Verifique se o usuário está autenticado (`auth.uid() == player_id`). A política `player_insert_own_games` exige que o `player_id` seja igual ao `auth.uid()`.

---

### Flutter não encontra o Supabase nas plataformas

Se o app funciona no macOS/Chrome mas não no Android/iOS:

1. Verifique se as `Redirect URLs` no Supabase incluem o esquema correto:
   - Android: `io.supabase.quizcrash://callback` (deep link) ou `http://localhost`
   - iOS: `io.supabase.quizcrash://callback` (URL scheme)
2. Configure o URL scheme no Flutter:
```yaml
# android/app/src/main/AndroidManifest.xml
<intent-filter>
  <action android:name="android.intent.action.VIEW"/>
  <category android:name="android.intent.category.DEFAULT"/>
  <category android:name="android.intent.category.BROWSABLE"/>
  <data android:scheme="io.supabase.quizcrash" android:host="callback"/>
</intent-filter>
```

---

## Fluxo Geral do Sistema

```
┌─────────────────────────────────────────────────────────┐
│                   DISPOSITIVO DO JOGADOR                  │
│                                                          │
│  ┌─────────────────────┐    ┌─────────────────────────┐  │
│  │   Jogo (Flutter)     │    │   Hive (local)          │  │
│  │                      │    │   ┌─────────────────┐   │  │
│  │  ┌───────────────┐   │    │   │ Perfis          │   │  │
│  │  │ QuizCrashGame  │───┼────┼──►│ Partidas        │   │  │
│  │  │                │   │    │   │ Preferências    │   │  │
│  │  │ GameOverState  │───┼────┼──►│ (cache offline) │   │  │
│  │  │ .save()        │   │    │   └─────────────────┘   │  │
│  │  └───────────────┘   │    └─────────────────────────┘  │
│  │         │            │                                 │
│  │         ▼            │                                 │
│  │  ┌──────────────────────────────────┐                  │
│  │  │ HybridGameRepository             │                  │
│  │  │ - save(): local primeiro, depois │                  │
│  │  │   tenta remoto se autenticado    │                  │
│  │  │ - getLeaderboard(): tenta remoto │                  │
│  │  │   fallback local                 │                  │
│  │  └────────────┬─────────────────────┘                  │
│  └───────────────┼─────────────────────────────────────────┘
│                  │ Internet (se disponível)
│                  ▼
│  ┌──────────────────────────────────────┐
│  │          SUPABASE (nuvem)             │
│  │                                      │
│  │  ┌──────────────┐  ┌──────────────┐  │
│  │  │ Auth Service  │  │ PostgreSQL    │  │
│  │  │ • cadastro    │  │ • profiles   │  │
│  │  │ • login       │  │ • games      │  │
│  │  │ • recovery    │  │ • leaderboard│  │
│  │  └──────────────┘  └──────────────┘  │
│  └──────────────────────────────────────┘
```

---

## Checklist Rápido

- [ ] Conta criada no [supabase.com](https://supabase.com)
- [ ] Projeto "quiz-crash" criado
- [ ] Script SQL executado (tabelas + índices + RLS)
- [ ] Chaves de API copiadas (Project URL + anon key)
- [ ] Chaves adicionadas ao projeto (Opção A, B ou C)
- [ ] `SupabaseConfig.init()` chamado no `core/main.dart`
- [ ] `flutter pub get` executado
- [ ] `flutter analyze` → **No issues found!**
- [ ] `flutter test` → **85/85 All tests passed!**
- [ ] App roda sem erros: `flutter run -d macos`
- [ ] (Opcional) Teste de login no app → usuário aparece no Supabase
