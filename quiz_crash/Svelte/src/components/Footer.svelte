<script lang="ts">
	const year = new Date().getFullYear();
</script>

<footer class="footer">
	<div class="footer-inner">
		<p class="footer-copy">
			&copy; {year} Impact Quiz. Todos os direitos reservados.
		</p>
		<nav class="footer-nav" aria-label="Links do rodapé">
			<a href="/privacy" class="footer-link">Privacidade</a>
			<a href="/terms" class="footer-link">Termos</a>
			<!-- Futuro: link para suporte / Discord / GitHub -->
		</nav>
	</div>
</footer>

<style>
	.footer {
		background: var(--color-surface);
		border-top: 1px solid var(--color-border);
		padding: 1.25rem 1.5rem;
	}

	.footer-inner {
		max-width: 1200px;
		margin: 0 auto;
		display: flex;
		align-items: center;
		justify-content: space-between;
		flex-wrap: wrap;
		gap: 0.5rem;
	}

	.footer-copy {
		font-size: 0.8rem;
		color: var(--color-text-muted);
	}

	.footer-nav {
		display: flex;
		gap: 1rem;
	}

	.footer-link {
		font-size: 0.8rem;
		color: var(--color-text-muted);
		transition: color var(--transition);
	}

	.footer-link:hover {
		color: var(--color-text);
	}

	@media (max-width: 480px) {
		.footer-inner {
			flex-direction: column;
			align-items: center;
			text-align: center;
		}
	}
</style>
