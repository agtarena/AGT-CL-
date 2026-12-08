# AGT CALL — Arquitetura inicial

## Plataformas
Uma base Flutter para Android, iOS, Windows, macOS e Web. O mesmo código de produto pode compartilhar autenticação, perfis, conversas e regras; permissões, áudio em segundo plano, janelas flutuantes, captura de tela e gravação exigem adaptadores específicos por sistema.

## Identidade e autenticação
- Reutilizar Supabase Auth do projeto AGT Arena: lbknsgfpfxkvypkxbcmy.
- Entrar com e-mail e senha existentes.
- Usar somente a publishable key no cliente.
- Nunca incluir service_role ou secret key no APK/desktop.
- A sessão do Supabase será persistida pelo SDK, mas não se deve presumir que o token de uma aplicação web já esteja compartilhado com o app nativo.
- Criar uma autorização própria agt_call_members e verificar no servidor/RLS se o usuário está aprovado e ativo.

## Dados sociais já encontrados
O banco já contém profiles, friend_requests, friendships, conversations, conversation_members e messages. O site também usa call_rooms, call_participants, call_signals e call_invites para chamadas WebRTC.

Não recriar essas tabelas nesta fundação. Antes de reutilizá-las no aplicativo, auditar as RPCs, políticas RLS, limites de participantes e fluxo de anexos.

## Limitação da chamada web existente
A implementação atual em social.html usa conexões WebRTC P2P, servidores STUN públicos do Google e sinalização pelo Supabase. Não foi identificado TURN nem SFU nessa configuração. Isso pode falhar em redes com NAT restritivo e a topologia mesh não escala bem para grupos grandes. Não prometer qualidade/estabilidade de Discord com esse desenho.

## Mídia recomendada
- Avaliar LiveKit como SFU para salas de voz e compartilhamento de tela multiplataforma.
- Token de acesso LiveKit deve ser emitido por Edge Function/servidor autenticado, nunca gerado com API secret no cliente.
- Para um piloto gratuito, limitar usuários simultâneos e medir minutos de mídia. LiveKit Cloud e TURN podem ter limites e custos; self-hosting exige uma máquina/servidor e manutenção.
- Considerar P2P somente para chamadas 1:1 de teste; não usar mesh sem limite em chamadas de grupo.

## Mensagens e anexos
- Reutilizar as conversas e amizades existentes após auditoria.
- Criar tabelas/policies próprias com prefixo agt_call_ apenas para recursos novos do app.
- Áudios, imagens e arquivos vão para Storage com políticas por conversa; aplicar limites de tamanho, tipo e retenção.

## Gravação e clipes
- Não gravar por padrão.
- Exigir ação explícita e indicador visível durante captura.
- Android: MediaProjection e foreground service com notificação persistente; overlay flutuante opcional e permissão específica.
- iOS: ReplayKit e fluxo de consentimento do sistema; não há overlay global livre sobre outros apps.
- Windows/macOS: APIs de captura do sistema.
- Priorizar codificação por hardware, resolução/FPS configuráveis e gravação local. Upload é opcional e deve ocorrer depois da partida.

## Ordem de implementação
1. Gate de membros AGT e perfis.
2. Adaptar amigos, conversas e mensagens.
3. Voz 1:1 e sala de voz piloto com SFU.
4. Áudio em segundo plano e notificações.
5. Compartilhamento de tela.
6. Gravação local e clipes.
7. Publicação e testes por plataforma.
