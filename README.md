# Jantar à Volta do Mundo · Edição de Natal

Página do jantar de Natal entre amigos (segunda-feira, 7 de dezembro de 2026). Cada casal sorteia **um prato** (entrada, prato principal ou sobremesa) e **um país**, e leva esse prato feito com a cozinha desse país.

## Como funciona

- Cada casal abre o link e carrega em **Sortear prato e país** no seu nome. A página pede confirmação antes de sortear.
- O sorteio é feito no servidor e fica guardado para todos.
- **Cada casal só sorteia uma vez**, e **nenhum prato nem país se repete**. Estas regras são garantidas pela base de dados, não pelo browser.
- A página atualiza-se sozinha. Quem a tiver aberta vê os sorteios dos outros casais aparecer, com a animação dos selos.

## Ficheiros

| Ficheiro | O que é |
|---|---|
| `index.html` | O site inteiro (HTML, CSS e JavaScript), servido pelo GitHub Pages |
| `og.png` | Imagem de pré-visualização do link no WhatsApp |
| `.github/workflows/manter-supabase-ativo.yml` | Lê a base de dados a cada 3 dias para o projeto gratuito do Supabase não entrar em pausa |

## Mudar dados do jantar

No painel do Supabase (projeto **jantar-volta-ao-mundo** → *Table Editor*):

- **Hora e local**: tabela `jantar`.
- **Nomes dos casais**: tabela `casais`.
- **Países disponíveis**: tabela `paises`, coluna `ativo`.

## Segurança

A chave no `index.html` é a chave publicável do Supabase. Só permite **ler** as tabelas públicas e chamar a função de sorteio. As tabelas têm *Row Level Security* sem políticas de escrita, e as permissões de inserir, alterar e apagar foram retiradas ao público.
