# AGT CALL — backend isolado

## Proteção da AGT Arena
O aplicativo usa tabelas próprias com prefixo `agt_call_`. Não altera páginas, pagamentos, autenticação, tabelas ou funções existentes do site.

## Implementado
- `agt_call_admins`: lista fechada de administradores.
- `agt_call_members`: pedido e status de associação (`pending`, `approved`, `rejected`, `blocked`).
- `agt_call_channels`: canal inicial `GERAL AGT`.
- `agt_call_messages`: mensagens de texto do canal geral.
- RLS habilitado nas quatro tabelas.
- A solicitação só pode ser criada pelo próprio usuário autenticado e nasce pendente.
- Só um usuário já cadastrado em `agt_call_admins` pode aprovar/rejeitar/alterar status.
- Só membros aprovados leem canais e mensagens ou enviam mensagens.
- Mensagens do canal geral entram na publicação Realtime.
- Nenhum administrador inicial foi cadastrado ainda: a identidade do proprietário precisa ser confirmada explicitamente.

## Aplicativo
- Login usa a conta Supabase Auth existente.
- Depois do login, o app consulta a associação no servidor.
- Usuário sem cadastro pode solicitar entrada.
- Usuário pendente/rejeitado/bloqueado não acessa o chat.
- Administrador vê pedidos pendentes e pode aprovar/rejeitar.
- Membros aprovados abrem o canal GERAL AGT com histórico e atualização em tempo real.

## Ainda não implementado
- Mensagens privadas, lista/solicitações de amizade, anexos e áudio.
- Voz e salas de voz: requerem infraestrutura de mídia e emissão segura de token LiveKit no servidor.
- Notificações, chamadas em segundo plano, overlay Android, compartilhamento de tela e gravação/clipes.
- A aprovação inicial do proprietário está pendente de confirmação de identidade.

## Custos e segurança
A chave publishable pode estar no cliente; service_role/secret nunca pode ir para APK ou desktop. O MVP de chat usa o Supabase já existente. Voz em grupo pode exigir SFU/TURN e gerar custos de tráfego; não habilitar sem estimar custos e configurar credenciais server-side.
