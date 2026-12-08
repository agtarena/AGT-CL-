# AGT CALL

Aplicativo independente de comunicação para membros autorizados do Clã AGT.

## Estado atual
- Flutter multiplataforma (Android, Windows, Web; iOS/macOS em pipeline).
- Login Supabase com a mesma conta do AGT Arena.
- Banco isolado do app com tabelas `agt_call_` e RLS.
- Solicitação de entrada e aprovação/rejeição pelo administrador.
- Canal `GERAL AGT` com mensagens de texto e atualização em tempo real.
- A identidade do administrador inicial ainda precisa ser confirmada pelo proprietário.

## Ainda em construção
Mensagens privadas, amizades, anexos/áudio, voz em grupo, chamadas em segundo plano, overlay, compartilhamento de tela e clipes.

## Build Android
O workflow GitHub Actions `AGT CALL multiplatform builds` gera o APK. Configure URL e chave publishable com `--dart-define`; nunca inclua service_role/secret no aplicativo.

## Segurança
As tabelas do app são separadas das tabelas sociais do site. Somente membros aprovados leem/escrevem no canal geral. A chave publishable é pública e a autorização real fica no RLS do banco.
