# sqlserver-max-index-lab

🇧🇷 Português · [🇺🇸 English](README.en.md)

Laboratório de **tuning em SQL Server**: um `SELECT MAX` que parece inofensivo, lê a tabela inteira a cada execução e ocupa o cache de memória. Com o índice certo, passa a ler 3 páginas.

![Antes e depois](docs/antes-depois.gif)

> Projeto de estudo com dados 100% fictícios, gerados por script. Reproduz um caso que resolvi no trabalho, em que a consulta caiu de cerca de 190 mil para 4 páginas por execução. Os números da animação são desse caso; a tabela abaixo é deste laboratório.

## Resultado do laboratório

Medido no SQL Server 2022 em Docker, com 1,5 milhão de linhas:

| | Antes | Depois |
|---|---:|---:|
| Leituras lógicas por execução | 54.007 | **3** |
| Volume lido por execução | ~422 MB | **24 KB** |
| Cache ocupado pela tabela | 419,2 MB | **0,1 MB** |

Contagens podem variar um pouco entre execuções.

## Rodando

Precisa de Docker. O script sobe um contêiner descartável, com senha aleatória, e o remove no fim:

```bash
./run_lab.sh            # 20 execuções da consulta
RUNS=200 ./run_lab.sh   # mais execuções
```

## Scripts

| Script | O que faz |
|---|---|
| `01_setup.sql` | Cria o banco `MaxIndexLab` e a tabela fictícia |
| `02_query.sql` | A consulta, com `STATISTICS IO` |
| `03_top_queries.sql` | Acha a consulta no cache de planos pelo **total** de leituras |
| `04_create_index.sql` | A correção |
| `05_buffer_pool.sql` | Mostra quem ocupa o cache de memória |
| `06_when_it_does_not_help.sql` | Limites do índice |
| `99_rollback.sql` | Remove o índice |

## Por que funciona

```sql
SELECT MAX(settlement_no) FROM dbo.receivables WHERE branch > '';

CREATE INDEX ix_receivables_settlement
    ON dbo.receivables (settlement_no DESC) INCLUDE (branch);
```

Sem o índice, o banco lê todas as linhas para saber qual é a maior. Com ele, começa no maior valor e para na primeira linha que passa no filtro.

## Cuidados
- **Total não é média.** `total_logical_reads` acumula todas as execuções desde que o plano entrou no cache. Para saber o custo de uma, divida por `execution_count`.
- **`DESC` não é obrigatório.** O SQL Server lê o índice nos dois sentidos: o crescente também fez 3 leituras.
- **Filtro que não encontra nada lê o índice inteiro:** 3.811 leituras no teste.
- **Índice tem custo de escrita e espaço.** Avalie antes de criar em produção.
- Se o `MAX` serve para gerar o próximo número, a solução definitiva é uma `SEQUENCE` ou `IDENTITY`.

O `01_setup.sql` apaga e recria o banco `MaxIndexLab`: use só em laboratório.

## Licença
MIT
