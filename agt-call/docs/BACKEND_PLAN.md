# AGT CALL — backend e estado funcional

## Segurança e isolamento
- O AGT CALL usa exclusivamente tabelas `agt_call_*`; não modifica tabelas, funções, pagamentos ou páginas existentes do AGT Arena.
- RLS está habilitado nas tabelas do aplicativo.
- Somente membros com status `approved` podem usar os recursos.
- A lista de administradores é separada; o administrador inicial confirmado é AGT Souza MVP.
- RPCs do aplicativo têm execução restrita a usuários autenticados.
- A chave service_role nunca é colocada no cliente.

## Funcionalidades no backend
- Associação: pedidos, aprovação/rejeição e bloqueio.
- Canal GERAL AGT com mensagens e Realtime.
- Busca de membros aprovados.
- Solicitações de amizade e resposta segura via RPC.
- Lista de amizades.
- Conversas diretas e em grupo; envio e leitura de mensagens privadas.
- Salas de voz, participantes e presença de sala.
- Edge Function `agt-call-livekit-token`, com JWT obrigatório, validação de membro aprovado e validação de participação ativa antes de emitir token LiveKit.

## Funcionalidades no aplicativo
- Abas GERAL, AMIGOS e VOZ; painel administrativo para aprovar, rejeitar, bloquear e liberar membros.
- Chat geral com histórico e atualização em tempo real.
- Busca de membros, envio e resposta a pedidos de amizade.
- Abertura de conversa direta entre amigos e mensagens privadas em tempo real.
- Criação/listagem/entrada em salas de voz, controles de microfone e saída.

## Dependência pendente para voz
O código de voz e a emissão segura de token estão implantados, mas a mídia não pode conectar enquanto não existirem os secrets do LiveKit no Supabase:
- `LIVEKIT_URL`
- `LIVEKIT_API_KEY`
- `LIVEKIT_API_SECRET`

Esses valores são obtidos ao criar um projeto LiveKit Cloud (ou servidor LiveKit próprio) e devem ser cadastrados como secrets da Edge Function no Supabase. Não colocar os valores no app, GitHub ou mensagens. A função responde 503 de forma segura enquanto estiver sem configuração.

## Ainda não concluído / validação necessária
- Teste ponta a ponta em aparelhos Android reais e com dois usuários.
- Grupos de texto: criação pela interface com seleção de amigos; chat de grupo usa a mesma tela de mensagens privadas.
- Convites e chamadas individuais recebidas, notificações push e reconexão automática.
- Voz em segundo plano, overlay Android e continuidade durante o AGT MOD.
- iOS ReplayKit/compartilhamento de tela, gravação e clipes.
- Áudio anexado/mensagens de voz gravadas.
- Distribuição iOS assinada exige credenciais Apple.
- A chamada LiveKit depende da configuração de secrets acima e teste de rede/microfone.

## Infraestrutura e custos
O chat usa o Supabase existente. Voz em grupo depende de tráfego de mídia via SFU/TURN e pode gerar custo conforme uso e plano do provedor. Não foi criada cobrança nem contratado serviço externo.
