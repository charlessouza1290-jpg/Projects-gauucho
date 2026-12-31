# Estado dos projetos e webhooks — 31/12/2026

Backup de documentação (sem segredos, sem builds). Builds novas da Colheita Maldita só sobem após playtest e aprovação do Charles.

## Webhooks da loja (loja-charles)
- Hotmart: ativo, eventos compra aprovada/completa/reembolsada. Testes 30/12 retornaram 200.
- Mercado Pago: Checkout Pro produção configurado. Entrega recente ainda sem venda real pra provar.
- Kiwify: 3 webhooks criados 31/12 (Kit Bruma & Fenda, Bruma Vende+, Bruma Obra), eventos compra aprovada, reembolso e assinatura cancelada, apontando para /webhook/kiwify do Worker loja-charles. Tokens guardados só como segredos na Cloudflare (nomes KIWIFY_WEBHOOK_SECRET, _2, _3) — valores nunca neste repo.
- Prova final de cada webhook: primeira venda real.
- Pendente: autorizar e-mail automático (Apps Script) — clique do Charles.

## Frentes em 31/12
- Colheita Maldita: QA de tudo em vídeo feito (relatório nesta pasta); Elias 2.5D/8 direções em refinamento; lançamento aguardando playtest RX 550.
- Aetheria Online e Fendas: BETA lançado, só feedback de jogador mexe.
- X @Char_lie520: perfil restaurado, banner novo, divulgação diária 4-5 posts.
- Kiwify: 11 livros com área de membros completa (PDF + capa original).
- Skyrim mod pacote 3: não instalou no PC do Charles, mods existentes intactos.
