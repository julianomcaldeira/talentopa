-- Catálogo de ERPs: somente produtos TOTVS

-- 1) Inclui TOTVS Datasul quando ainda não existir
insert into public.softwares (nome, descricao, empresa_desenvolvedora)
select 'TOTVS Datasul', 'ERP TOTVS Datasul para manufatura, suprimentos e custos', 'TOTVS'
where not exists (select 1 from public.softwares where nome = 'TOTVS Datasul')
  and not exists (select 1 from public.softwares where nome = 'Datasul');

-- 2) Remove o ERP Senior (sem módulos, habilidades ou projetos vinculados)
delete from public.softwares
where nome = 'Senior'
  and empresa_desenvolvedora = 'Senior'
  and not exists (select 1 from public.modulos m where m.software_id = public.softwares.id)
  and not exists (select 1 from public.consultor_habilidades ch where ch.software_id = public.softwares.id)
  and not exists (select 1 from public.projetos p where p.software_id = public.softwares.id);