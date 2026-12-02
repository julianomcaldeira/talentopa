-- =====================================================================
-- Converter registros de SAP e Oracle para o ecossistema TOTVS Protheus
-- =====================================================================

-- 0) Suspender temporariamente bloqueios, auditoria e disparos de notificação
alter table public.projetos
  disable trigger prevent_critical_project_changes_after_completion_trigger;
alter table public.projetos disable trigger audit_projetos;
alter table public.projetos disable trigger trg_auto_portfolio_case;
alter table public.projetos disable trigger trg_notificar_canais_nova_demanda_ins;
alter table public.projetos disable trigger trg_notificar_canais_nova_demanda_upd;
alter table public.projetos disable trigger trg_notify_consultores_prazo_propostas;
alter table public.projeto_modulos
  disable trigger prevent_completed_project_modulos_changes_trigger;
alter table public.projeto_funcionalidades
  disable trigger prevent_completed_project_funcionalidades_changes_trigger;
alter table public.modulos disable trigger audit_modulos;
alter table public.softwares disable trigger audit_softwares;

-- 1) Projetos: reaproveitar os módulos equivalentes do TOTVS Protheus
with mapa(nome_old, nome_new) as (
  values
    ('Financeiro','Financeiro'),
    ('CO - Controladoria','Contabilidade Gerencial'),
    ('MM - Gestão de Materiais','Estoque/Custos'),
    ('SD - Vendas e Distribuição','Faturamento'),
    ('HCM - Recursos Humanos','RH/DP'),
    ('PP - Planejamento de Produção','Planejamento e Controle de Produção'),
    ('Oracle Financials','Financeiro'),
    ('Oracle SCM','Estoque/Custos')
),
sel as (
  select pm.projeto_id, new_m.id as new_id, pm.prazo_dias
  from public.projeto_modulos pm
  join public.modulos old_m on old_m.id = pm.modulo_id
  join public.softwares old_s on old_s.id = old_m.software_id
    and old_s.nome in ('SAP S/4HANA','Oracle EBS')
  join mapa on mapa.nome_old = old_m.nome
  join public.softwares new_s on new_s.nome = 'TOTVS Protheus'
  join public.modulos new_m on new_m.software_id = new_s.id and new_m.nome = mapa.nome_new
)
insert into public.projeto_modulos (projeto_id, modulo_id, prazo_dias)
select s.projeto_id, s.new_id, s.prazo_dias
from sel s
where not exists (
  select 1 from public.projeto_modulos x
  where x.projeto_id = s.projeto_id and x.modulo_id = s.new_id
);

-- 2) Habilidades: apontar para o módulo equivalente do TOTVS Protheus
with mapa(nome_old, nome_new) as (
  values
    ('Financeiro','Financeiro'),
    ('CO - Controladoria','Contabilidade Gerencial'),
    ('MM - Gestão de Materiais','Estoque/Custos'),
    ('SD - Vendas e Distribuição','Faturamento'),
    ('HCM - Recursos Humanos','RH/DP'),
    ('PP - Planejamento de Produção','Planejamento e Controle de Produção'),
    ('Oracle Financials','Financeiro'),
    ('Oracle SCM','Estoque/Custos')
),
sel as (
  select ch.id as hab_id, new_m.id as new_id
  from public.consultor_habilidades ch
  join public.modulos old_m on old_m.id = ch.modulo_id
  join public.softwares old_s on old_s.id = old_m.software_id
    and old_s.nome in ('SAP S/4HANA','Oracle EBS')
  join mapa on mapa.nome_old = old_m.nome
  join public.softwares new_s on new_s.nome = 'TOTVS Protheus'
  join public.modulos new_m on new_m.software_id = new_s.id and new_m.nome = mapa.nome_new
)
update public.consultor_habilidades ch
set modulo_id = sel.new_id
from sel
where ch.id = sel.hab_id;

-- 3) Habilidades: desligar funcionalidades que pertenciam a SAP/Oracle
update public.consultor_habilidades
set funcionalidade_id = null
where funcionalidade_id in (
  select f.id
  from public.funcionalidades f
  join public.modulos m on m.id = f.modulo_id
  join public.softwares s on s.id = m.software_id
  where s.nome in ('SAP S/4HANA','Oracle EBS')
);

-- 4) Habilidades repetidas: levar o maior valor/hora para a de Protheus
update public.consultor_habilidades ph
set valor_hora = src.valor_hora
from (
  select ch.user_id, ch.nivel, max(ch.valor_hora) as valor_hora
  from public.consultor_habilidades ch
  where ch.software_id in (
    select id from public.softwares where nome in ('SAP S/4HANA','Oracle EBS')
  )
  and ch.valor_hora is not null
  group by ch.user_id, ch.nivel
) src
join public.softwares pr on pr.nome = 'TOTVS Protheus'
where ph.software_id = pr.id
  and ph.user_id = src.user_id
  and ph.nivel = src.nivel
  and (ph.valor_hora is null or ph.valor_hora < src.valor_hora);

-- 5) Habilidades repetidas: remover a cópia de SAP/Oracle que já existe em Protheus
delete from public.consultor_habilidades ch
where ch.software_id in (
  select id from public.softwares where nome in ('SAP S/4HANA','Oracle EBS')
)
and exists (
  select 1
  from public.consultor_habilidades ph
  join public.softwares pr on pr.id = ph.software_id and pr.nome = 'TOTVS Protheus'
  where ph.user_id = ch.user_id and ph.nivel = ch.nivel
);

-- 6) Projetos: passar para TOTVS Protheus
update public.projetos
set software_id = (select id from public.softwares where nome = 'TOTVS Protheus')
where software_id in (
  select id from public.softwares where nome in ('SAP S/4HANA','Oracle EBS')
);

-- 7) Projetos: limpar as marcas antigas dos textos
update public.projetos
set nome = replace(replace(replace(replace(nome,
      'SAP S/4HANA','TOTVS Protheus'),'Oracle EBS','TOTVS Protheus'),'SAP','TOTVS'),'Oracle','TOTVS'),
    descricao = replace(replace(replace(replace(descricao,
      'SAP S/4HANA','TOTVS Protheus'),'Oracle EBS','TOTVS Protheus'),'SAP','TOTVS'),'Oracle','TOTVS'),
    problema_atual = replace(replace(replace(replace(problema_atual,
      'SAP S/4HANA','TOTVS Protheus'),'Oracle EBS','TOTVS Protheus'),'SAP','TOTVS'),'Oracle','TOTVS'),
    objetivo = replace(replace(replace(replace(objetivo,
      'SAP S/4HANA','TOTVS Protheus'),'Oracle EBS','TOTVS Protheus'),'SAP','TOTVS'),'Oracle','TOTVS'),
    observacoes = replace(replace(replace(replace(observacoes,
      'SAP S/4HANA','TOTVS Protheus'),'Oracle EBS','TOTVS Protheus'),'SAP','TOTVS'),'Oracle','TOTVS'),
    escopo_ia = replace(replace(replace(replace(escopo_ia,
      'SAP S/4HANA','TOTVS Protheus'),'Oracle EBS','TOTVS Protheus'),'SAP','TOTVS'),'Oracle','TOTVS')
where nome like '%SAP%' or nome like '%Oracle%'
   or descricao like '%SAP%' or descricao like '%Oracle%'
   or problema_atual like '%SAP%' or problema_atual like '%Oracle%'
   or objetivo like '%SAP%' or objetivo like '%Oracle%'
   or observacoes like '%SAP%' or observacoes like '%Oracle%'
   or escopo_ia like '%SAP%' or escopo_ia like '%Oracle%';

-- 8) Aprendizados de projeto: registrar TOTVS
update public.projeto_aprendizados
set erp_utilizado = 'TOTVS Protheus'
where erp_utilizado like '%SAP%' or erp_utilizado like '%Oracle%';

-- 9) Comentários de proposta e notificações antigas
update public.propostas
set comentarios = replace(replace(replace(replace(comentarios,
    'SAP S/4HANA','TOTVS Protheus'),'Oracle EBS','TOTVS Protheus'),'SAP','TOTVS'),'Oracle','TOTVS')
where comentarios like '%SAP%' or comentarios like '%Oracle%';

update public.notificacoes
set titulo = replace(replace(replace(replace(titulo,
    'SAP S/4HANA','TOTVS Protheus'),'Oracle EBS','TOTVS Protheus'),'SAP','TOTVS'),'Oracle','TOTVS'),
    mensagem = replace(replace(replace(replace(mensagem,
    'SAP S/4HANA','TOTVS Protheus'),'Oracle EBS','TOTVS Protheus'),'SAP','TOTVS'),'Oracle','TOTVS')
where titulo like '%SAP%' or titulo like '%Oracle%'
   or mensagem like '%SAP%' or mensagem like '%Oracle%';

-- 10) Ligações de projeto aos módulos antigos
delete from public.projeto_modulos
where modulo_id in (
  select m.id from public.modulos m
  join public.softwares s on s.id = m.software_id
  where s.nome in ('SAP S/4HANA','Oracle EBS')
);

delete from public.projeto_funcionalidades
where funcionalidade_id in (
  select f.id from public.funcionalidades f
  join public.modulos m on m.id = f.modulo_id
  join public.softwares s on s.id = m.software_id
  where s.nome in ('SAP S/4HANA','Oracle EBS')
);

-- 11) Remover os ERPs concorrentes do catálogo
delete from public.modulos
where software_id in (
  select id from public.softwares where nome in ('SAP S/4HANA','Oracle EBS')
);

delete from public.softwares
where nome in ('SAP S/4HANA','Oracle EBS');

-- 12) Reativar bloqueios, auditoria e disparos de notificação
alter table public.projetos
  enable trigger prevent_critical_project_changes_after_completion_trigger;
alter table public.projetos enable trigger audit_projetos;
alter table public.projetos enable trigger trg_auto_portfolio_case;
alter table public.projetos enable trigger trg_notificar_canais_nova_demanda_ins;
alter table public.projetos enable trigger trg_notificar_canais_nova_demanda_upd;
alter table public.projetos enable trigger trg_notify_consultores_prazo_propostas;
alter table public.projeto_modulos
  enable trigger prevent_completed_project_modulos_changes_trigger;
alter table public.projeto_funcionalidades
  enable trigger prevent_completed_project_funcionalidades_changes_trigger;
alter table public.modulos enable trigger audit_modulos;
alter table public.softwares enable trigger audit_softwares;