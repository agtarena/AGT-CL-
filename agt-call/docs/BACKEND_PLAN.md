# AGT CALL — plano de backend isolado

## Regra principal
O aplicativo é separado do site. Não alterar as páginas, políticas, tabelas, funções, pagamentos ou autenticação já usados pelo AGT Arena/AGT Social.

## Auditoria inicial (somente leitura)
- Projeto Supabase ativo: `lbknsgfpfxkvypkxbcmy`.
- A chave `sb_publishable` usada pelo site está ativa e é apropriada para cliente público. Nunca usar service_role/secret no APK.
- O banco já possui tabelas sociais (`profiles`, `friend_requests`, `friendships`, `conversations`, `conversation_members`, `messages`, `call_rooms`, `call_participants`, `call_signals`, `call_invites`).
- As políticas atuais dessas tabelas verificam autenticação e/ou participação, mas não verificam aprovação específica no AGT CALL. Portanto, o APK não deve consumir essas tabelas diretamente como se fossem exclusivas do clã.
- Todas as tabelas sociais existentes listadas na auditoria estão com RLS habilitado. Não foram alteradas.

## Estratégia para não mexer no site
Criar um conjunto isolado de tabelas com prefixo `agt_call_` para o aplicativo. A primeira etapa será `agt_call_admins` e `agt_call_members`. Depois, mensagens, amizades, grupos e sinalização de chamadas também terão tabelas próprias do AGT CALL, protegidas por RLS que exige membro aprovado.

## Administração
- Um único administrador inicial: o proprietário do AGT CALL.
- Apenas esse administrador poderá aprovar, bloquear, revogar ou remover membros.
- Nenhum usuário poderá se promover a administrador ou aprovar a própria entrada.
- O ID do administrador precisa ser confirmado antes de inserir o registro inicial. Não presumir que o registro de administrador já existente no AGT Arena é o mesmo dono do novo app.

## Fluxo de acesso
1. Usuário entra com a conta existente do AGT Arena (Supabase Auth).
2. Se ainda não existir associação, pode enviar pedido de acesso.
3. O pedido fica pendente e o app não libera chats, amigos ou voz.
4. O administrador aprova ou rejeita.
5. Somente membros aprovados acessam dados do AGT CALL; bloqueados/revogados perdem o acesso.

## Voz
A arquitetura de voz será adicionada após a autorização de membros. O cliente nunca conterá chaves secretas do provedor de mídia. Tokens de sala serão emitidos no servidor após validar o membro aprovado.

## Estado
Este documento é planejamento. Nenhuma tabela, política ou função do Supabase foi criada ou modificada nesta etapa.
