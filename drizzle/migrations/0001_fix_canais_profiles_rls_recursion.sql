-- Helper: canal visível para partes do projeto (sem recursão de RLS)
CREATE OR REPLACE FUNCTION public.canal_visivel_para_usuario(_canal_id uuid, _user_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
      FROM public.parceiro_respostas pr
      JOIN public.projetos p ON p.id = pr.projeto_id
     WHERE pr.canal_id = _canal_id
       AND p.empresa_user_id = _user_id
  ) OR EXISTS (
    SELECT 1
      FROM public.parceiro_respostas pr2
      JOIN public.canal_consultores cc ON cc.canal_id = pr2.canal_id
     WHERE pr2.canal_id = _canal_id
       AND cc.consultor_user_id = _user_id
       AND cc.status = 'ativo'::status_canal_consultor
  );
$$;

GRANT EXECUTE ON FUNCTION public.canal_visivel_para_usuario(uuid, uuid) TO authenticated, service_role;

DROP POLICY IF EXISTS "Project parties view canal" ON public.canais;
CREATE POLICY "Project parties view canal"
ON public.canais FOR SELECT
TO authenticated
USING (public.canal_visivel_para_usuario(id, auth.uid()));

-- Helper: dono de canal enxerga perfis dos consultores vinculados (sem tocar em canais via RLS)
CREATE OR REPLACE FUNCTION public.is_canal_owner_of_consultor(_consultor_user_id uuid, _user_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
      FROM public.canal_consultores cc
      JOIN public.canais c ON c.id = cc.canal_id
     WHERE cc.consultor_user_id = _consultor_user_id
       AND c.user_id = _user_id
  );
$$;

GRANT EXECUTE ON FUNCTION public.is_canal_owner_of_consultor(uuid, uuid) TO authenticated, service_role;

DROP POLICY IF EXISTS "Canal owners view linked consultor profiles" ON public.profiles;
CREATE POLICY "Canal owners view linked consultor profiles"
ON public.profiles FOR SELECT
TO authenticated
USING (public.is_canal_owner_of_consultor(user_id, auth.uid()));
