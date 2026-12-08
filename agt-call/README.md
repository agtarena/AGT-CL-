# AGT CALL

Aplicativo independente de comunicação para membros autorizados do Clã AGT.

## Objetivo
Construir um cliente multiplataforma Flutter para Android, iOS, Windows, macOS e Web, usando a mesma autenticação Supabase da AGT Arena.

## Build de prévia Android
O workflow GitHub Actions `AGT CALL multiplatform builds` compila o APK Android de prévia usando a URL e a chave publishable pública já utilizadas pelo AGT Social. O APK de prévia permite validar login e interface; não libera áreas privadas enquanto a autorização de membros não estiver pronta.

## Estado desta fundação
- Projeto Flutter inicial criado.
- Tema visual AGT (preto e roxo).
- Login com Supabase Auth usando a conta existente.
- Nenhuma tabela, função, autenticação, pagamento ou fluxo da AGT Arena foi alterado.
- A entrada nas áreas internas permanece bloqueada até a próxima etapa criar e validar a autorização exclusiva de membros AGT.
- Chamadas, mensagens, compartilhamento de tela, gravação e clipes ainda não estão implementados nesta fundação.

## Requisitos
- Flutter estável compatível com Dart 3.10 ou superior.
- Android SDK para gerar APK.
- Xcode em macOS para compilar iOS/macOS.
- Visual Studio com workload Desktop development with C++ para Windows.

## Configuração
Passe as credenciais públicas do projeto Supabase por \`--dart-define\`; nunca coloque uma \`service_role\` ou secret key no aplicativo.

Comandos:
- flutter pub get
- flutter run --dart-define=SUPABASE_URL=https://lbknsgfpfxkvypkxbcmy.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=SUA_CHAVE_PUBLICAVEL

A chave publishable é destinada a clientes públicos. A autorização de membros deverá ser aplicada no servidor com RLS; esconder botões no aplicativo não é segurança.

## Próxima etapa
1. Criar uma tabela isolada \`agt_call_members\` com RLS para autorizar somente membros aprovados.
2. Implementar a verificação real de membro antes de liberar o app.
3. Adaptar mensagens e amizades existentes.
4. Escolher e configurar a infraestrutura de mídia para voz em grupo. O WebRTC P2P atualmente usado no AGT Social não deve ser considerado pronto para salas grandes: ele usa apenas STUN público, sem TURN/SFU.
5. Adicionar voz em segundo plano, notificações, compartilhamento de tela e captura de clipes com APIs nativas e permissões de cada plataforma.

## Observação sobre custos
O código e os SDKs usados são open source. Isso não significa que retransmissão de mídia, TURN/SFU, armazenamento de clipes, tráfego ou distribuição nas lojas sejam sempre gratuitos. O MVP deve usar limites controlados e medir consumo antes de abrir para todo o clã.
