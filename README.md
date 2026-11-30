# LearningModelingLanguage

Ambiente imersivo de metaverso na plataforma **Roblox** para o ensino e a aprendizagem da modelagem em **UML**. O ambiente cobre os diagramas de **Classes**, **Casos de Uso**, **Sequência** e **Atividades**.

Este é o produto do Trabalho de Conclusão de Curso *LearningModelingLanguage: Um Ambiente Imersivo de Metaverso para Aprendizagem de Linguagem de Modelagem*, do curso de Engenharia de Software da Universidade de Brasília, Faculdade de Ciências e Tecnologias em Engenharia (UnB/FCTE), 2026.

## O que o ambiente oferece

- **Chegada:** apelido neutro ("Estudante N"), tutorial de três passos e totem com o mapa das zonas.
- **Praça de convivência:**
  - totem de aquecimento, com perguntas respondidas pela posição dos avatares;
  - bancada de montagem de uso coletivo.
- **Biblioteca:**
  - uma trilha por diagrama, com o diagrama construído no chão em escala caminhável;
  - 27 painéis de leitura no total, cada trilha terminando com um erro comum e um resumo da notação;
  - glossário e mirante.
- **Ala dos Desafios:** quatro portas cujo estado (bloqueada, disponível ou concluída) é calculado no servidor para cada estudante.
- **Salas de desafio:**
  - três perguntas respondidas atravessando portas, com a ordem sorteada para cada estudante;
  - montagem individual do diagrama a partir de peças;
  - selo de ouro ou de prata sobre o avatar;
  - teletransporte até a porta do próximo desafio.
- **Servidor autoritativo:** respostas, montagem e progressão são validadas no servidor, e os gabaritos ficam no `ServerStorage`, que não é enviado aos clientes.
- **Persistência e métricas:** o progresso e as métricas de interação são gravados no `DataStore`.

## Conteúdo do repositório

```
LearningModelingLanguage.rbxl       arquivo do ambiente completo (zonas construídas + scripts)
src/                                scripts em Luau, nas mesmas pastas do Explorer do Roblox Studio
├── ReplicatedStorage/Shared/Config/
│   ├── RoomOrder.lua               ordem dos desafios (progressão)
│   ├── Rooms/*.lua                 textos dos painéis das trilhas, um arquivo por diagrama
│   ├── Warmup.lua                  perguntas do totem de aquecimento
│   └── Bancada.lua                 peças e encaixes da bancada da praça
├── ServerScriptService/
│   ├── Main.server.lua             inicializa os serviços e liga portas, eventos e métricas
│   └── Services/                   Identity, Progress, Room, Study, Presence, Warmup,
│                                   Assembly, Quiz, Reward e Metrics
├── ServerStorage/
│   ├── Desafios/                   Perguntas.lua e Montagens.lua (com os gabaritos)
│   └── Ferramentas/                TrailBuilder, BibliotecaExtras, DesafiosBuilder e ExportarMetricas
└── StarterPlayer/StarterPlayerScripts/
                                    LobbyClient, BibliotecaClient, QuizClient e MontagemClient
```

Correspondência entre os arquivos e os objetos do Studio:

| Arquivo | Objeto no Studio |
|---|---|
| `*.server.lua` | `Script` |
| `*.client.lua` | `LocalScript` |
| `*.lua` | `ModuleScript` |

Cada arquivo tem o mesmo nome do objeto, sem a extensão. O arquivo `.rbxl` já contém todos esses scripts. A pasta `src/` serve para leitura, revisão e versionamento do código.

## Como executar

1. Instale o [Roblox Studio](https://create.roblox.com) (gratuito, Windows ou macOS). O ambiente foi desenvolvido e testado na versão 0.748.
2. Abra o arquivo `LearningModelingLanguage.rbxl` no Studio (*File > Open from File*).
3. Clique em **Play** (F5) para testar sozinho. Para testar com mais de um jogador, use a aba *Test > Clients and Servers*.

O **progresso** e as **métricas** dependem do `DataStore`, que só funciona em um place publicado:

- **Sem publicar:** o progresso fica em memória durante a sessão e as métricas não são gravadas.
- **Publicado:**
  1. Publique o place na sua conta (*File > Publish to Roblox*).
  2. Ative *Game Settings > Security > Enable Studio Access to API Services*.
  3. A partir daí, o progresso persiste entre sessões e as métricas passam a ser gravadas (`Progress_v1` e `Metrics_v1`).

## Como alterar o conteúdo

O conteúdo fica em arquivos de dados, separado do código dos serviços.

| O que alterar | Onde | Como aplicar |
|---|---|---|
| Perguntas dos desafios, respostas e explicação de cada erro | `ServerStorage/Desafios/Perguntas.lua` | Lidas pelo `QuizService` durante a execução; basta editar o módulo |
| Montagens dos desafios (esqueleto, encaixes, peças e distratores) | `ServerStorage/Desafios/Montagens.lua` | Na barra de comandos do Studio (*View > Command Bar*), no modo de edição: `require(game.ServerStorage.Ferramentas.DesafiosBuilder).todas()` |
| Ordem dos desafios | `ReplicatedStorage/Shared/Config/RoomOrder.lua` | Lida durante a execução |
| Perguntas do totem de aquecimento | `ReplicatedStorage/Shared/Config/Warmup.lua` | Lidas durante a execução |
| Peças e respostas da bancada da praça | `ReplicatedStorage/Shared/Config/Bancada.lua` | Lidas durante a execução; os encaixes precisam existir na bancada do ambiente (`Praca.BancadaMontagem`) |
| Textos dos painéis das trilhas | `ReplicatedStorage/Shared/Config/Rooms/*.lua` | Aplicados pelo `TrailBuilder` quando a trilha é construída. Nas trilhas já construídas, também se pode editar o texto direto no painel (`SurfaceGui`) |
| Itens da biblioteca (glossário, mirante, ambientação) | `ServerStorage/Ferramentas/BibliotecaExtras.lua` | `require(game.ServerStorage.Ferramentas.BibliotecaExtras).tudo()` |

As ferramentas de edição apagam o que elas mesmas criaram antes de construir. Por isso, podem ser executadas de novo sem duplicar objetos.

Um **diagrama novo** (por exemplo, Componentes ou Implantação) precisa de dados próprios e também de uma trilha, uma sala de desafio e uma porta na Ala dos Desafios. Esses elementos podem ser criados a partir dos que já existem.

## Exportar as métricas

No place publicado, com o acesso às APIs ativado, rode na barra de comandos (modo de edição):

```lua
require(game.ServerStorage.Ferramentas.ExportarMetricas:Clone()).exportar({
    desde = "AAAA-MM-DD", ate = "AAAA-MM-DD", excluir = { --[[UserIds de teste]] }
})
```

O resultado aparece em `ServerStorage.MetricasExportadas`:

- `Eventos_csv`: um evento por linha;
- `Resumo_csv`: uma linha por sessão;
- `Perguntas_csv`: acertos na primeira tentativa de cada pergunta;
- `Mapa_usuarios`: correspondência entre o UserId e um código anônimo (U01, U02…).

**`Mapa_usuarios` identifica pessoas.** Esse conteúdo não deve ser versionado nem publicado. Antes de salvar o place, apague a pasta `MetricasExportadas`.

## Arquitetura em resumo

- **Cliente-servidor do Roblox, com o servidor como autoridade.**
  - Os clientes apenas desenham o estado que o servidor envia a cada estudante.
  - O único pedido do cliente é `QuizAnswer`, que envia a posição da porta escolhida.
- **Comunicação:**
  - eventos remotos `GetProgress`, `ProgressUpdated`, `Notify`, `PainelLido`, `QuizState`, `QuizAnswer` e `MontagemState`;
  - interações com objetos por `ProximityPrompt` e `ClickDetector`.
- **Padrões:**
  - *Service/Singleton*: um `ModuleScript` por responsabilidade;
  - *Observer*: `BindableEvents` ligados ao `MetricsService`;
  - *State*: estado de cada desafio e etapas dentro da sala;
  - conteúdo descrito em dados.
- **Carregamento:** `StreamingEnabled` ativo; o cliente carrega só as partes próximas ao avatar.

A documentação completa (requisitos, decisões de *design*, diagramas UML e validação com usuários) está na monografia do trabalho.
