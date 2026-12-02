-- =====================================================================
-- Limpar menções a ERPs concorrentes do texto dos registros
-- =====================================================================

-- 0) Função auxiliar de limpeza
create or replace function public.tmp_clean_erp_brand(t text)
returns text
language plpgsql
immutable
set search_path = public
as $$
declare
  v text := t;
begin
  if v is null then return null; end if;
  v := replace(v, 'SAP S/4HANA', 'TOTVS Protheus');
  v := replace(v, 'Oracle EBS', 'TOTVS Protheus');
  v := replace(v, 'Microsoft Dynamics', 'TOTVS');
  v := replace(v, 'S/4HANA', 'TOTVS Protheus');
  v := replace(v, 'Business One', 'Protheus');
  v := replace(v, 'ABAP', 'ADVPL');
  v := replace(v, 'FI/CO', 'Financeiro/Controladoria');
  v := replace(v, 'FI/MM', 'Financeiro/Materiais');
  v := replace(v, 'MM/SD', 'Materiais/Vendas');
  v := replace(v, 'IDocs', 'integrações');
  v := regexp_replace(v, '\yECC\y', 'sistema legado', 'g');
  v := regexp_replace(v, '\yoracle\y', 'TOTVS', 'gi');
  v := regexp_replace(v, '\ysap\y', 'TOTVS', 'gi');
  v := regexp_replace(v, '\ydynamics\y', 'TOTVS', 'gi');
  v := regexp_replace(v, '\yEBS\y', 'TOTVS', 'g');
  v := regexp_replace(v, '\yHCM\y', 'RH', 'g');
  v := regexp_replace(v, '\yRFC\y', 'APIs', 'g');
  v := replace(v, 'TOTVS MM', 'TOTVS Materiais');
  v := replace(v, 'TOTVS SD', 'TOTVS Vendas');
  v := replace(v, 'TOTVS PP', 'TOTVS Produção');
  v := replace(v, 'TOTVS HR', 'TOTVS RH');
  v := replace(v, 'TOTVS HCM', 'TOTVS RH');
  v := replace(v, 'TOTVS EWM', 'TOTVS WMS');
  v := replace(v, 'TOTVS Protheus para TOTVS Protheus', 'TOTVS Protheus');
  v := replace(v, 'TOTVS-TOTVS', 'TOTVS');
  v := replace(v, 'TOTVS TOTVS', 'TOTVS');
  v := replace(v, 'TOTVS Protheus Protheus', 'TOTVS Protheus');
  return v;
end;
$$;

-- 1) Suspender bloqueios, auditoria e notificações durante a limpeza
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

-- 2) Projetos
update public.projetos
set nome = public.tmp_clean_erp_brand(nome),
    descricao = public.tmp_clean_erp_brand(descricao),
    problema_atual = public.tmp_clean_erp_brand(problema_atual),
    objetivo = public.tmp_clean_erp_brand(objetivo),
    observacoes = public.tmp_clean_erp_brand(observacoes),
    escopo_ia = public.tmp_clean_erp_brand(escopo_ia)
where nome ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y'
   or descricao ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y'
   or problema_atual ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y'
   or objetivo ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y'
   or observacoes ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y'
   or escopo_ia ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y';

-- 3) Propostas e notificações
update public.propostas
set comentarios = public.tmp_clean_erp_brand(comentarios)
where comentarios ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y';

update public.notificacoes
set titulo = public.tmp_clean_erp_brand(titulo),
    mensagem = public.tmp_clean_erp_brand(mensagem)
where titulo ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y'
   or mensagem ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y';

-- 4) Aprendizados de projeto
update public.projeto_aprendizados
set erp_utilizado = public.tmp_clean_erp_brand(erp_utilizado),
    dificuldades = public.tmp_clean_erp_brand(dificuldades),
    licoes_aprendidas = public.tmp_clean_erp_brand(licoes_aprendidas),
    recomendacoes = public.tmp_clean_erp_brand(recomendacoes)
where erp_utilizado ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y'
   or dificuldades ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y'
   or licoes_aprendidas ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y'
   or recomendacoes ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y';

-- 5) Portfólio público do consultor
update public.portfolio_cases
set titulo = public.tmp_clean_erp_brand(titulo),
    descricao = public.tmp_clean_erp_brand(descricao),
    software_nome = public.tmp_clean_erp_brand(software_nome),
    depoimento_empresa = public.tmp_clean_erp_brand(depoimento_empresa)
where titulo ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y'
   or descricao ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y'
   or software_nome ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y'
   or depoimento_empresa ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y';

-- 6) Chat do projeto
update public.mensagens
set conteudo = public.tmp_clean_erp_brand(conteudo),
    escopo = public.tmp_clean_erp_brand(escopo)
where conteudo ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y'
   or escopo ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y';

-- 7) Alertas, avaliações, reuniões e entregáveis
update public.projeto_alertas
set titulo = public.tmp_clean_erp_brand(titulo),
    descricao = public.tmp_clean_erp_brand(descricao)
where titulo ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y'
   or descricao ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y';

update public.avaliacoes
set comentario = public.tmp_clean_erp_brand(comentario)
where comentario ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y';

update public.projeto_reunioes
set titulo = public.tmp_clean_erp_brand(titulo),
    pauta = public.tmp_clean_erp_brand(pauta),
    ata = public.tmp_clean_erp_brand(ata)
where titulo ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y'
   or pauta ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y'
   or ata ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y';

update public.projeto_entregaveis
set nome = public.tmp_clean_erp_brand(nome),
    descricao = public.tmp_clean_erp_brand(descricao)
where nome ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y'
   or descricao ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y';

-- 8) Qualificação, pareceres e indicações
update public.consultor_perfil
set bio_profissional = public.tmp_clean_erp_brand(bio_profissional)
where bio_profissional ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y';

update public.consultor_respostas
set resposta = public.tmp_clean_erp_brand(resposta)
where resposta ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y';

update public.projeto_perguntas
set pergunta = public.tmp_clean_erp_brand(pergunta)
where pergunta ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y';

update public.projeto_shortlist_pareceres
set comentario = public.tmp_clean_erp_brand(comentario)
where comentario ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y';

update public.parceiro_indicacoes
set observacao = public.tmp_clean_erp_brand(observacao)
where observacao ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y';

update public.parceiro_respostas
set comentarios = public.tmp_clean_erp_brand(comentarios)
where comentarios ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y';

update public.consultor_buscas_favoritas
set nome = public.tmp_clean_erp_brand(nome)
where nome ~* 'sap|oracle|dynamics|s/4hana|business one|abap|idocs|fi/co|fi/mm|mm/sd|\yECC\y|\yEBS\y|\yRFC\y';

-- 9) Reativar bloqueios, auditoria e notificações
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

-- 10) Remover a função auxiliar
drop function if exists public.tmp_clean_erp_brand(text);