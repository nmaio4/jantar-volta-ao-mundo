# Jantar à Volta do Mundo · Edição de Natal

Página do jantar de Natal entre amigos (segunda-feira, 7 de dezembro de 2026). Cada casal sorteia o seu país e leva uma **entrada**, um **prato principal** e uma **sobremesa** desse país, em porções pequenas.

## Como funciona

- Cada casal abre o link e carrega em **Sortear país** no seu nome. A página pede confirmação antes de sortear.
- O país é escolhido **ao acaso no servidor**, entre os países ativos que ainda ninguém tirou.
- **Cada casal só sorteia uma vez** e **nenhum país se repete**. As duas regras são garantidas pela base de dados, não pelo browser: um segundo sorteio do mesmo casal é recusado, e dois sorteios ao mesmo tempo são feitos um a seguir ao outro.
- A página atualiza-se sozinha. Quem a tiver aberta vê os sorteios dos outros casais aparecer, com a animação dos selos.

## Ficheiros

| Ficheiro | O que é |
|---|---|
| `index.html` | O site inteiro (HTML, CSS e JavaScript), servido pelo GitHub Pages |
| `og.png` | Imagem de pré-visualização do link no WhatsApp |
| `supabase/schema.sql` | Tabelas, permissões e a função `sortear()` |
| `.github/workflows/manter-supabase-ativo.yml` | Lê a base de dados a cada 3 dias para o projeto gratuito não entrar em pausa |

## Mudar dados do jantar

Tudo se muda no painel do Supabase (projeto **jantar-volta-ao-mundo** → *Table Editor*). Não é preciso mexer no código:

- **Hora e local**: tabela `jantar`, colunas `hora` (ex.: `20:00`) e `local`.
- **Nomes dos casais**: tabela `casais`, coluna `nome`.
- **Países disponíveis**: tabela `paises`, coluna `ativo`.
- **Anular um sorteio** (só em caso de engano): apagar a linha desse casal na tabela `sorteios`. O casal volta a poder sortear.

## Segurança

As chaves no `index.html` são as chaves públicas do Supabase. Só permitem **ler** as tabelas e chamar a função `sortear()`. Todas as tabelas têm *Row Level Security* sem políticas de escrita, e as permissões de inserir, alterar e apagar foram retiradas ao público.
