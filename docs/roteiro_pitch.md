# Roteiro do pitch (5 a 7 minutos)

Slides: [`docs/pitch_slides.pdf`](pitch_slides.pdf). Duração-alvo: **cerca de 6min30**, o que dá folga de 30 segundos para cada lado do limite.

## Divisão

| Integrante | Slides | Tempo aproximado | Papel na fala |
|---|---|---|---|
| Vitor | 1, 12, 13, 14 | 1min40 | abre, apresenta a Big Idea e as recomendações, fecha |
| Clara | 2, 7, 8 | 1min35 | problema, pergunta-guia e os dois achados principais |
| Matheus | 3, 4, 9, 10 | 1min50 | fontes, pipeline, ranking por território e fronteira |
| Vinicius | 5, 6, 11 | 1min25 | qualidade dos dados, cenário e antes e depois |

O ritmo de leitura em voz alta é de cerca de 130 palavras por minuto. Cada fala abaixo foi escrita para caber no tempo indicado. Se o ensaio passar de 7 minutos, cortem as frases marcadas com *(opcional)*.

---

## Slide 1 · Capa — **Vitor** (0:00–0:20)

> Olá! Nós somos Clara, Matheus, Vinicius e Vitor. Neste projeto cruzamos dados do INPE e do IBGE para entender a relação entre o desmatamento e o rebanho bovino na Amazônia Legal, de 2008 a 2025. E a conclusão está no título: a floresta pode parar de cair sem o boi parar de crescer.

## Slide 2 · O problema — **Clara** (0:20–0:55)

> Todo ano a Amazônia perde milhares de quilômetros quadrados de floresta. A pecuária é apontada como o principal destino dessa terra, mas a gente queria testar isso com dados, estado por estado e ano a ano. Por isso a nossa pergunta-guia tem duas partes: primeiro, o rebanho bovino acompanha o desmatamento? E segundo, quais estados concentram a perda de floresta quando a gente leva em conta o tamanho de cada território?

## Slide 3 · Os dados — **Matheus** (0:55–1:30)

> Usamos quatro fontes públicas. A principal é o PRODES, do INPE: são 835 mil polígonos de desmatamento mapeados por satélite. Do IBGE vieram três fontes: o rebanho bovino de cada estado, ano a ano; a API de Localidades, que liga a sigla do estado, usada pelo INPE, ao código do IBGE; e o Censo 2022, com a área de cada estado. A chave que une tudo é estado mais ano, e todas as respostas brutas estão salvas no repositório.

## Slide 4 · O pipeline — **Matheus** (1:30–1:55)

> O caminho tem três notebooks. O primeiro extrai, limpa e integra os dados. O segundo carrega tudo num banco SQLite e roda as consultas SQL. O terceiro faz a análise e os gráficos. No fim saem o resumo executivo e este pitch. Qualquer pessoa consegue rodar de novo, do início ao fim, sem internet.

## Slide 5 · Qualidade e integração — **Vinicius** (1:55–2:30)

> Antes de analisar, a gente garantiu que os dados estavam certos. Os 835 mil polígonos viraram uma base de 162 linhas, que são 9 estados vezes 18 anos. Usamos join, merge left, merge inner e concat, todos com validação: nenhum merge duplicou linhas. No banco, cada tabela tem chave primária e estrangeira, e a consulta de qualidade confirma zero nulos e zero chaves duplicadas. *(opcional)* São 8 consultas SQL, com JOIN de três tabelas e funções de janela.

## Slide 6 · O cenário — **Vinicius** (2:30–3:00)

> Esse é o cenário geral. Em 18 anos foram derrubados quase 140 mil quilômetros quadrados, praticamente a área do estado do Amapá. A série tem três fases: o desmatamento cai até 2012, volta a subir até o pico de 2022 e, desde então, cai forte: 59% a menos em 2025.

## Slide 7 · Achado 1: no tempo — **Clara** (3:00–3:35)

> Agora a primeira parte da pergunta. Colocamos as duas séries na mesma base, 2008 igual a 100. A linha azul é o rebanho: cresceu 46%, quase em linha reta, mais 33 milhões de cabeças. A laranja é o desmatamento: caiu, subiu e caiu de novo. E repare em 2023 a 2025: o desmatamento despencou e o rebanho continuou acima de 100 milhões. Ano a ano, um não segue o outro.

## Slide 8 · Achado 2: no mapa — **Clara** (3:35–4:05)

> Mas quando a gente compara os estados entre si, a história muda. Cada ponto é um estado. Quanto mais ele desmatou, mais bois ele ganhou, com correlação de 0,81. Pará, Mato Grosso e Rondônia aparecem entre os primeiros nas duas medidas. Correlação não prova causa, mas mostra onde olhar. Então a resposta é: no mapa, o boi avança onde a floresta cai; no tempo, não depende dela para crescer.

## Slide 9 · Achado 3: pelo território — **Matheus** (4:05–4:35)

> Agora a segunda parte da pergunta. Em quilômetros quadrados, o Pará lidera com folga: 40% de todo o desmatamento. Mas quando a gente divide pelo tamanho do estado, Rondônia vai para o primeiro lugar: perdeu 7,1% do seu território em floresta em 18 anos. O Acre passa à frente do Pará, e o Amazonas, que é enorme, cai para o sexto lugar.

## Slide 10 · Achado 4: a fronteira — **Matheus** (4:35–5:00)

> E o desmatamento está mudando de lugar. A fatia do Amazonas subiu de 7% para 17% do total da região, enquanto o Pará caiu de 46% para 36%. Em 2021 e 2022, o Amazonas foi o segundo estado que mais desmatou. A nova fronteira está no sul do Amazonas.

## Slide 11 · Antes e depois — **Vinicius** (5:00–5:30)

> Uma parte do trabalho foi aprender a contar essa história. À esquerda, o gráfico como sai na primeira tentativa: nove cores, legenda, grade e um título que não diz nada. À direita, o mesmo dado: os outros estados em cinza, cor só no Pará e no Amazonas, nome direto na linha e um título que já entrega a conclusão.

## Slide 12 · Big Idea — **Vitor** (5:30–5:50)

> Juntando tudo, a nossa Big Idea: proteger a floresta não exige frear a pecuária. Entre 2022 e 2025 o desmatamento caiu 59% e o rebanho se manteve. Por isso, governos e frigoríficos devem concentrar fiscalização e rastreabilidade do gado nos quatro estados que somam 85% da perda.

## Slide 13 · Recomendações — **Vitor** (5:50–6:20)

> São três ações. Primeira: fiscalizar onde está a perda, no Pará, Mato Grosso, Amazonas e Rondônia, com prioridade ao sul do Amazonas. Segunda: rastrear o boi do nascimento ao abate, para que frigorífico e banco não financiem gado de área desmatada. Terceira: medir também pelo tamanho do estado, para Rondônia e Acre não ficarem escondidos. Sabemos das limitações: o cruzamento é por estado, e não por fazenda, e o próximo passo é cruzar com dados de pastagem.

## Slide 14 · Painel e encerramento — **Vitor** (6:20–6:35)

> Esse é o nosso painel final, com tudo num lugar só. O código, os dados e as consultas estão no GitHub, no link do slide. Obrigado!

---

## Dicas para a gravação

- **Formato sugerido:** chamada no Google Meet ou Teams gravada, com os slides compartilhados em tela cheia e a câmera de quem fala ligada. Quem não está falando deixa o microfone fechado.
- **Passagem de vez:** quem termina diz o nome do próximo ("Agora o Matheus mostra as fontes"), o que ajuda a mostrar que **todos falam**.
- **Ensaio cronometrado:** façam uma passada completa antes de gravar. Abaixo de 5min ou acima de 7min, a nota cai.
- **Depois de gravar:**
  1. Suba no YouTube como **Não listado** ou no Google Drive com acesso "Qualquer pessoa com o link".
  2. Abra o link numa **aba anônima** para confirmar que funciona sem login.
  3. Cole o link no `README.md` (seção "Vídeo do pitch") e no campo de texto da tarefa.
