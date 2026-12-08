# Fluxo do pipeline

![Fluxo do pipeline](fluxo_pipeline.png)

O mesmo fluxo em Mermaid (o GitHub desenha o diagrama abaixo):

```mermaid
flowchart LR
    subgraph F[Fontes públicas]
        P[INPE/PRODES<br/>API WFS · 835.274 polígonos]
        R[IBGE/SIDRA 3939<br/>rebanho bovino UF × ano]
        L[IBGE Localidades<br/>sigla ↔ código da UF]
        C[IBGE/SIDRA 4714<br/>Censo 2022: área e população]
    end
    subgraph N1[01_extracao_integracao.ipynb]
        B[(dados/brutos)]
        LP[Limpeza e quarentena<br/>do PRODES]
        AG[Agregação<br/>feição → UF × ano]
        J[join · merge left · merge inner · concat<br/>validate= + indicator=True]
        T[(dados/tratados/*.csv)]
    end
    subgraph N2[02_etl_sql.ipynb]
        DB[(dados/projeto.db<br/>4 tabelas com PK e FK)]
        Q[sql/consultas.sql<br/>8 consultas]
    end
    subgraph N3[03_eda_visualizacao.ipynb]
        G[8 gráficos + antes e depois<br/>figuras/*.png]
        PF[Painel final]
    end
    subgraph E[Entrega]
        RE[docs/resumo_executivo.pdf]
        PS[docs/pitch_slides.pdf + vídeo]
    end
    P & R & L & C --> B --> LP --> AG --> J --> T --> DB --> Q --> G --> PF --> RE & PS
```

| Etapa | Entrada | Saída | Validação |
|---|---|---|---|
| Extração | APIs do INPE e do IBGE | `dados/brutos/` (JSON e CSV.gz) | proveniência com URL e SHA-256 do PRODES |
| Limpeza | PRODES bruto | 835.274 polígonos válidos, 0 em quarentena | `assert` de que nenhuma linha se perde |
| Agregação | polígonos | 162 linhas UF × ano | soma de área igual antes e depois |
| Integração | PRODES, rebanho, UF, Censo | `base_uf_ano` (162 × 11) | `validate=`, `indicator=True`, contagem de linhas antes e depois |
| Carga SQL | CSVs tratados | `projeto.db` | PK, FK, `NOT NULL`, consulta de qualidade (nº 1) |
| Análise | consultas 2, 4, 6, 7 e 8 | gráficos e painel | totais iguais em consultas diferentes |
