# Impact Quiz — Plataforma Web (SvelteKit)

Container web para o jogo **Impact Quiz** exportado em HTML5. Construído com SvelteKit, TypeScript e Vite, preparado para integração futura com Supabase.

---

## Estrutura do projeto

```
Svelte/
├── src/
│   ├── routes/
│   │   ├── +layout.svelte      # Layout global (Header + Footer)
│   │   └── +page.svelte        # Página principal com o jogo
│   ├── lib/
│   │   └── index.ts            # Utilitários compartilhados
│   ├── components/
│   │   ├── Header.svelte       # Cabeçalho responsivo
│   │   ├── Footer.svelte       # Rodapé
│   │   └── GameContainer.svelte # iframe + loading + erro
│   ├── stores/
│   │   └── gameStore.ts        # Estado global (jogador, fase, pontuação…)
│   ├── services/
│   │   └── gameService.ts      # postMessage + stubs Supabase
│   ├── assets/                 # Imagens e fontes da plataforma
│   └── app.css                 # Variáveis CSS e reset global
├── static/
│   └── game/                   # ← Cole aqui o export HTML5 do jogo
│       ├── index.html
│       ├── assets/
│       ├── js/
│       ├── css/
│       └── media/
├── .env.example                # Variáveis de ambiente (Supabase)
├── package.json
├── svelte.config.js
├── vite.config.ts
└── tsconfig.json
```

---

## Como executar

### Pré-requisitos

- Node.js ≥ 18
- npm ≥ 9

### Instalação

```bash
cd quiz_crash/Svelte
npm install
```

### Desenvolvimento

```bash
npm run dev
```

Acesse `http://localhost:5173`.

### Build para produção

```bash
npm run build
npm run preview   # visualiza o build localmente
```

---

## Como inserir o export HTML5 do jogo

1. Exporte o Impact Quiz como **HTML5** no seu engine (ex: Godot, Construct, GDevelop).
2. Copie **todo o conteúdo** da pasta exportada para `static/game/`.
3. Certifique-se de que o arquivo principal se chama `index.html`.
4. Execute `npm run dev` — o jogo aparecerá automaticamente no iframe.

**Estrutura esperada após o export:**

```
static/game/
├── index.html      ← arquivo principal do jogo
├── assets/         ← sprites, sons, fontes
├── js/             ← scripts compilados
├── css/            ← estilos do jogo
└── media/          ← vídeos ou áudio
```

---

## Comunicação Svelte ↔ Jogo (postMessage)

O `gameService.ts` escuta mensagens do iframe e atualiza o `gameStore`. Para enviar eventos do jogo para a plataforma, use:

```javascript
// Dentro do jogo HTML5 exportado
window.parent.postMessage({ type: 'SCORE_UPDATE', payload: { points: 100 } }, '*');
```

### Eventos suportados

| type                  | payload                          | Efeito na store           |
|-----------------------|----------------------------------|---------------------------|
| `GAME_STARTED`        | —                                | `isPlaying = true`        |
| `GAME_OVER`           | —                                | `isGameOver = true`       |
| `SCORE_UPDATE`        | `{ points: number }`             | Incrementa `score`        |
| `PHASE_COMPLETE`      | —                                | Avança `currentPhase`     |
| `LIFE_LOST`           | —                                | Decrementa `lives`        |
| `ACHIEVEMENT_UNLOCKED`| `{ id, name, description }`      | Adiciona em `achievements`|

---

## Integração Supabase (futura)

1. Crie um projeto em [supabase.com](https://supabase.com).
2. Copie `.env.example` para `.env` e preencha as variáveis.
3. Instale o cliente: `npm install @supabase/supabase-js`.
4. Implemente os stubs em `src/services/gameService.ts` (marcados com `[FUTURO]`).

### Funcionalidades planejadas

- Autenticação (email/senha, OAuth)
- Leaderboard global
- Conquistas persistidas
- Perfil do jogador
- Salvamento de progresso por fase

---

## Publicação em produção

### Vercel (recomendado para SvelteKit)

```bash
npm install -g vercel
vercel
```

### Netlify

```bash
npm install @sveltejs/adapter-netlify
# Altere o adapter em svelte.config.js
netlify deploy --prod
```

### Node.js (servidor próprio)

```bash
npm install @sveltejs/adapter-node
# Altere o adapter em svelte.config.js
npm run build
node build/index.js
```

---

## Fluxo de dados

```
Impact Quiz (HTML5 export)
        │ postMessage
        ▼
 GameContainer.svelte (iframe)
        │ gameService.connectToGame()
        ▼
 gameService.ts (handleGameEvent)
        │ gameStore.update()
        ▼
 gameStore.ts (estado reativo)
        │ $derived / subscribe
        ▼
 Header / Page / outros componentes
        │ [futuro]
        ▼
 Supabase (Auth + Database)
```
