-- Jantar à Volta do Mundo · esquema da base de dados (Supabase / Postgres)
-- Aplicado ao projeto "jantar-volta-ao-mundo". Serve para recriar tudo de raiz noutro projeto.
--
-- Regras garantidas pelo servidor (não pelo browser):
--   1. Cada casal só sorteia uma vez          -> sorteios.casal_id é chave primária + verificação em sortear()
--   2. Nenhum país se repete                   -> sorteios.pais_id é unique
--   3. O país é escolhido ao acaso no servidor -> sortear() escolhe entre os países ativos e livres
--   4. Sorteios em simultâneo não colidem      -> pg_advisory_xact_lock serializa as chamadas
--   5. O público só lê                         -> RLS só com políticas de leitura + revoke de escrita

create table public.jantar (
  id int primary key default 1 check (id = 1),
  data date not null,
  hora text not null default '',
  local text not null default ''
);

create table public.casais (
  id text primary key,
  nome text not null check (char_length(nome) between 1 and 60),
  ordem int not null default 0
);

create table public.paises (
  id text primary key,
  nome text not null,
  de text not null,
  codigo text not null check (char_length(codigo) between 2 and 4),
  ativo boolean not null default true
);

create table public.sorteios (
  casal_id text primary key references public.casais(id) on delete cascade,
  pais_id text not null unique references public.paises(id),
  sorteado_em timestamptz not null default now()
);

alter table public.jantar   enable row level security;
alter table public.casais   enable row level security;
alter table public.paises   enable row level security;
alter table public.sorteios enable row level security;

create policy "leitura pública" on public.jantar   for select to anon, authenticated using (true);
create policy "leitura pública" on public.casais   for select to anon, authenticated using (true);
create policy "leitura pública" on public.paises   for select to anon, authenticated using (true);
create policy "leitura pública" on public.sorteios for select to anon, authenticated using (true);

revoke insert, update, delete, truncate on public.jantar, public.casais, public.paises, public.sorteios from anon, authenticated;

create or replace function public.sortear(p_casal text)
returns json
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_pais text;
  v_quando timestamptz;
begin
  if not exists (select 1 from public.casais c where c.id = p_casal) then
    raise exception 'casal_inexistente';
  end if;

  perform pg_advisory_xact_lock(hashtext('jantar_volta_ao_mundo_sorteio'));

  if exists (select 1 from public.sorteios s where s.casal_id = p_casal) then
    raise exception 'ja_sorteado';
  end if;

  select p.id into v_pais
    from public.paises p
   where p.ativo
     and not exists (select 1 from public.sorteios s where s.pais_id = p.id)
   order by random()
   limit 1;

  if v_pais is null then
    raise exception 'sem_paises';
  end if;

  insert into public.sorteios (casal_id, pais_id) values (p_casal, v_pais)
  returning sorteado_em into v_quando;

  return json_build_object('casal_id', p_casal, 'pais_id', v_pais, 'sorteado_em', v_quando);
end;
$$;

revoke all on function public.sortear(text) from public;
grant execute on function public.sortear(text) to anon;

-- Dados do jantar
insert into public.jantar (id, data) values (1, '2026-12-07');

-- Os nomes verdadeiros dos casais estão só na base de dados (tabela casais), não neste repositório.
insert into public.casais (id, nome, ordem) values
  ('c1', 'Casal 1', 1),
  ('c2', 'Casal 2', 2),
  ('c3', 'Casal 3', 3);

insert into public.paises (id, nome, de, codigo) values
  ('jpn','Japão','do Japão','JPN'),
  ('mex','México','do México','MEX'),
  ('ind','Índia','da Índia','IND'),
  ('mar','Marrocos','de Marrocos','MAR'),
  ('tha','Tailândia','da Tailândia','THA'),
  ('ita','Itália','de Itália','ITA'),
  ('lbn','Líbano','do Líbano','LBN'),
  ('per','Peru','do Peru','PER'),
  ('grc','Grécia','da Grécia','GRC'),
  ('kor','Coreia do Sul','da Coreia do Sul','KOR'),
  ('bra','Brasil','do Brasil','BRA'),
  ('vnm','Vietname','do Vietname','VNM'),
  ('fra','França','de França','FRA'),
  ('tur','Turquia','da Turquia','TUR'),
  ('esp','Espanha','de Espanha','ESP'),
  ('chn','China','da China','CHN'),
  ('usa','EUA (Sul)','do Sul dos EUA','USA'),
  ('arg','Argentina','da Argentina','ARG'),
  ('moz','Moçambique','de Moçambique','MOZ'),
  ('deu','Alemanha','da Alemanha','DEU');
