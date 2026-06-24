/**
 * Ponto de re-exportação da biblioteca interna.
 * Use este arquivo para expor utilitários compartilhados.
 *
 * Exemplo de importação:
 *   import { formatScore } from '$lib';
 */

/** Formata um número de pontuação para exibição (ex: 1234567 → "1.234.567") */
export function formatScore(score: number): string {
	return new Intl.NumberFormat('pt-BR').format(score);
}

/** Formata tempo em segundos para "MM:SS" */
export function formatTime(seconds: number): string {
	const m = Math.floor(seconds / 60).toString().padStart(2, '0');
	const s = (seconds % 60).toString().padStart(2, '0');
	return `${m}:${s}`;
}

/** Retorna uma saudação baseada no horário local */
export function getGreeting(): string {
	const h = new Date().getHours();
	if (h < 12) return 'Bom dia';
	if (h < 18) return 'Boa tarde';
	return 'Boa noite';
}
