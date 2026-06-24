import adapter from '@sveltejs/adapter-auto';
import { vitePreprocess } from '@sveltejs/vite-plugin-svelte';

/** @type {import('@sveltejs/kit').Config} */
const config = {
	preprocess: vitePreprocess(),
	kit: {
		// adapter-auto escolhe o adaptador certo para o ambiente de deploy.
		// Troque por adapter-static para geração estática ou adapter-node para Node.js.
		adapter: adapter(),
		alias: {
			// Atalhos de importação para manter os paths limpos
			$components: 'src/components',
			$stores: 'src/stores',
			$services: 'src/services',
			$assets: 'src/assets'
		}
	}
};

export default config;
