<script lang="ts">
	import { gameStore } from '$stores/gameStore';

	const score = $derived($gameStore.score);
	const playerName = $derived($gameStore.playerName);
</script>

<header class="header">
	<div class="header-inner">
		<a href="/" class="logo" aria-label="Impact Quiz — Início">
			<span class="logo-icon">🎮</span>
			<span class="logo-text">Impact <strong>Quiz</strong></span>
		</a>

		<nav class="nav" aria-label="Navegação principal">
			<!-- Futuras rotas: Ranking, Perfil, Conquistas -->
			<a href="/" class="nav-link">Jogar</a>
			<a href="/leaderboard" class="nav-link">Ranking</a>
			<a href="/profile" class="nav-link">Perfil</a>
		</nav>

		<div class="header-actions">
			{#if playerName}
				<span class="player-badge">
					<span class="player-name">{playerName}</span>
					<span class="player-score">{score} pts</span>
				</span>
			{:else}
				<!-- Placeholder para botão de login via Supabase Auth -->
				<button class="btn-login" aria-label="Entrar na conta">Entrar</button>
			{/if}
		</div>
	</div>
</header>

<style>
	.header {
		position: sticky;
		top: 0;
		z-index: 100;
		background: var(--color-surface);
		border-bottom: 1px solid var(--color-border);
		backdrop-filter: blur(8px);
	}

	.header-inner {
		max-width: 1200px;
		margin: 0 auto;
		padding: 0 1.5rem;
		height: 64px;
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 1rem;
	}

	.logo {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		color: var(--color-text);
		font-size: 1.1rem;
		text-decoration: none;
		white-space: nowrap;
	}

	.logo-icon {
		font-size: 1.4rem;
	}

	.logo-text strong {
		color: var(--color-primary);
	}

	.nav {
		display: flex;
		gap: 0.25rem;
	}

	.nav-link {
		padding: 0.4rem 0.75rem;
		border-radius: var(--radius-md);
		color: var(--color-text-muted);
		font-size: 0.9rem;
		transition: color var(--transition), background var(--transition);
	}

	.nav-link:hover {
		color: var(--color-text);
		background: var(--color-surface-alt);
	}

	.header-actions {
		display: flex;
		align-items: center;
		gap: 0.75rem;
	}

	.player-badge {
		display: flex;
		flex-direction: column;
		align-items: flex-end;
		line-height: 1.2;
	}

	.player-name {
		font-size: 0.85rem;
		font-weight: 600;
		color: var(--color-text);
	}

	.player-score {
		font-size: 0.75rem;
		color: var(--color-accent);
	}

	.btn-login {
		padding: 0.4rem 1rem;
		border-radius: var(--radius-md);
		border: 1px solid var(--color-primary);
		background: transparent;
		color: var(--color-primary);
		font-size: 0.9rem;
		font-weight: 600;
		cursor: pointer;
		transition: background var(--transition), color var(--transition);
	}

	.btn-login:hover {
		background: var(--color-primary);
		color: #fff;
	}

	/* Responsivo — mobile */
	@media (max-width: 640px) {
		.nav {
			display: none;
		}

		.header-inner {
			padding: 0 1rem;
		}
	}
</style>
