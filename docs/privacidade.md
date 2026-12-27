# Dados do usuário e privacidade

O flavor `dev` não fala com o Firebase. O que segue vale para `stg` e `prod`.

- **Conta**: Firebase Authentication, como convidado (anônimo), e-mail/senha ou Google. A sessão fica no
  aparelho (refresh token do Firebase).
- **Progresso**: progresso por questão, XP e streak são gravados primeiro **no aparelho** (SQLite e
  preferências locais) e espelhados no Firestore em `users/{uid}/progress`, inclusive para convidados.
  As [regras](../firestore.rules) só permitem ler e gravar o próprio documento. O progresso de convidado
  é mesclado à conta no login.
- **Trilhas**: as lições concluídas de cada tópico ficam só no aparelho e não são sincronizadas.
- **Perfil**: telefone e bio ficam só no aparelho, em armazenamento seguro. O avatar vai para o Firebase
  Storage e tem leitura pública.
- **Telemetria**: início e fim de sessão, questão respondida (tópico, nível, acerto, tempo), questão
  reportada e streak, via Firebase Analytics, e falhas via Crashlytics. O app não define um id de usuário
  nesses serviços.
- **Notificações**: o token FCM é guardado em `users/{uid}/fcm_tokens`.
- **Segurança**: dados de sessão no Keychain/Keystore, App Check ativado no app e build de produção
  ofuscado. O banco de questões é público e somente leitura.
- O app não exibe anúncios e não vende dados.

## Limitação conhecida

Sair da conta não apaga o progresso do aparelho. Se outra pessoa entrar com outra conta no mesmo aparelho,
verá o progresso local anterior e ele será mesclado à conta dela.
