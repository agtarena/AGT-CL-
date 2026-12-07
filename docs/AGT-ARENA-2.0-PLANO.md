# AGT Arena 2.0 — Plano de evolução

## Direção aprovada

- Modernizar a interface mantendo a identidade preto + roxo neon da AGT.
- Separar claramente áreas públicas, áreas exclusivas para membros e administração.
- Preservar o funcionamento atual de cadastros, autenticação, rankings, loja, perfis e integrações.
- Evoluir por módulos pequenos, verificáveis e reversíveis.

## Estado encontrado na auditoria inicial

### Site (repositório `agtarena/AGT-CL-`, branch principal `main`)
- `index.html`: página inicial, navegação, autenticação no menu, pesquisa global, rankings diário/mensal e patentes.
- `meu-perfil.html`: perfil, biografia, avatares, nicks, fundos e histórico de pontuação.
- `social.html`: pedidos de amizade, amizades, conversas, mensagens, presença e estrutura de chamadas de voz.
- `loja.html`: carteira, histórico de moedas, catálogo, compras, equipamentos e fluxo de pagamento.
- `ranking-mensal.html`: consulta do ranking mensal.
- `inscricao.html`: recrutamento/cadastro.

### Supabase
Projeto existente: `AGT OFICIAL CLÃ`.
Tabelas relevantes já existentes incluem:
- Identidade e pontuação: `profiles`, `profile_nicks`, `agt_ranking_daily`, `points_ledger`.
- Social: `friend_requests`, `friendships`, `conversations`, `conversation_members`, `messages`.
- Chamadas: `call_rooms`, `call_participants`, `call_signals`, `call_invites`.
- Loja: `agt_wallets`, `agt_wallet_transactions`, `agt_store_items`, `agt_user_items`, `agt_profile_equipment`, `agt_coin_orders`.
- Eventos e controles: `events`, `admin_roles`, além de tabelas de presença e recompensas.

Não criar tabelas ou duplicar sistemas antes de validar o que já existe e o que falta.

## Arquitetura de acesso

### Público
- Página inicial, identidade do clã e recrutamento.
- Rankings diário, mensal e patentes.
- Notícias e eventos marcados como públicos.
- Perfis públicos com somente os campos aprovados para exibição.

### Membros autenticados
- Perfil completo e personalização.
- AGT Social: amizades, mensagens, grupos e chamadas.
- Carteira, loja, inventário e conquistas.
- Participação em eventos e campeonatos.
- Notificações e preferências da conta.

### Administração
- Gestão de membros, notícias, eventos, itens e moderação.
- Ações privilegiadas sempre verificadas no banco, nunca apenas escondidas no HTML.

## Fases de implementação

### Fase 0 — Proteção e inventário
1. Trabalhar na branch `agt-arena-2.0`, sem publicar mudanças diretamente em `main`.
2. Registrar estado atual e dependências das páginas.
3. Revisar políticas RLS, funções SECURITY DEFINER, permissões de execução, autenticação e Storage.
4. Testar os fluxos críticos antes de mexer na interface.

### Fase 1 — Identidade visual e navegação
1. Definir tokens visuais compartilhados: fundos, superfícies opacas, bordas, roxo, neon, tipografia, sombras e espaçamentos.
2. Criar cabeçalho/menu responsivo e navegação coerentes entre as páginas.
3. Modernizar cards, botões, formulários, tabelas, estados vazios e carregamento.
4. Garantir leitura e contraste no celular.
5. Manter URLs e funcionalidades atuais durante a transição.

### Fase 2 — Experiência do membro
1. Painel inicial após login com resumo do perfil, moedas, posição e notificações.
2. Completar perfis públicos/privados e estatísticas individuais.
3. Integrar conquistas, medalhas e títulos ao histórico real do jogador.
4. Finalizar experiência de amizades, mensagens, grupos e presença.

### Fase 3 — Competitivo e comunidade
1. Eventos com inscrições, regras, datas e resultados.
2. Campeonatos e desafios com classificação auditável.
3. Notícias e comunicados com publicação administrativa.
4. Central de notificações e histórico de atividade.

### Fase 4 — Rewards e administração
1. Evoluir loja, inventário, equipamentos e carteira sem duplicar moedas.
2. Criar regras transparentes para recompensas e conquistas.
3. Painel administrativo com permissões verificadas no banco.
4. Relatórios e estatísticas gerais do clã.

### Fase 5 — Qualidade e publicação
1. Testar em Android, telas pequenas e desktop.
2. Validar login, cadastro, ranking, perfil, compra, mensagens e chamadas.
3. Verificar políticas RLS, funções e acesso a arquivos.
4. Revisar SEO, acessibilidade, desempenho e erros de console.
5. Integrar a branch à `main` somente após aprovação e testes.

## Pontos de segurança identificados para revisão

A primeira leitura dos Security Advisors apontou:
- Funções SECURITY DEFINER expostas para execução por `anon` e/ou `authenticated` (incluindo funções sociais, de chamadas, loja e administração).
- Proteção contra senhas vazadas desativada.
- Uma função com `search_path` mutável.

Esses avisos precisam ser avaliados função por função. Não revogar permissões em lote sem conferir dependências e testar os fluxos. A chave `service_role` nunca deve aparecer no frontend.

Também considerar que tabelas novas podem não ser expostas automaticamente pela Data API: revisar grants e RLS explicitamente.

## Critérios de aceite para cada entrega

- Nenhuma função existente removida sem substituição testada.
- Nenhuma alteração destrutiva de dados.
- Acesso público e privado aplicado no banco, não apenas na interface.
- Testes de desktop e celular.
- Fluxos críticos validados antes de mesclar na branch principal.
- Registro das alterações e instruções de reversão.

## Próxima entrega técnica

Concluir o inventário de segurança e dependências; depois implementar a primeira camada visual compartilhada e o painel do membro, começando pela página inicial e navegação.


## Progresso de implementação

### Entrega 1 — Camada visual e painel do jogador
- [x] Criada a branch isolada `agt-arena-2.0`.
- [x] Criado `agt-v2.css` com a primeira camada visual compartilhada.
- [x] Aplicada a camada visual à página inicial sem reescrever seus módulos.
- [x] Criada a página `painel.html`, exclusiva para sessões autenticadas.
- [x] Adicionado o acesso ao painel dentro da área de membro no menu da página inicial.
- [x] Painel consulta perfil, saldo via RPC autenticada, amizades, pedidos pendentes, histórico da carteira, eventos futuros e ranking diário mais recente.
- [x] Consultas usam o cliente Supabase já existente e a chave publishable; nenhuma chave privilegiada foi adicionada.
- [x] Verificado no banco que o ranking diário mais recente contém 28 registros, permitindo calcular a classificação do dia sem baixar o histórico inteiro.
- [ ] Validar visualmente em navegador Android e desktop e conferir os dados com uma conta de membro real.
- [ ] Aplicar a camada visual às demais páginas e executar os testes de regressão.

### Limitações conhecidas desta primeira entrega
- O painel mostra a pontuação e a posição do jogador apenas quando o nick atual corresponde a um registro do último dia disponível no ranking.
- A lista de eventos depende de registros com `starts_at` futuro.
- Conquistas e notificações ainda não foram criadas; os espaços correspondentes entram nas próximas fases.
- A branch ainda não foi publicada no GitHub Pages nem mesclada à `main`.


## Atualização visual — perfil e social
- [x] `meu-perfil.html`: conectado à camada visual `agt-v2.css` e aplicado acabamento 2.0 sem substituir a lógica existente de perfil, histórico, patentes e conquistas.
- [x] `social.html`: conectado à camada visual `agt-v2.css` e aplicado acabamento 2.0 sem substituir conversas, amigos, solicitações ou chamadas.
- [x] Estilos isolados por classes de página para reduzir interferência com as demais telas.
- [ ] Testar visualmente em celular e desktop com conta de membro; validar permissões/RLS e fluxos reais antes de publicar.
