CREATE OR REPLACE FUNCTION public.is_empresa_gestor(_user_id uuid, _empresa_user_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT _user_id = _empresa_user_id
    OR EXISTS (
      SELECT 1 FROM public.empresa_usuarios eu
      WHERE eu.user_id = _user_id
        AND eu.empresa_user_id = _empresa_user_id
        AND eu.ativo = true
        AND eu.papel = ANY (ARRAY['rmo'::papel_empresa_usuario,'coordenador'::papel_empresa_usuario,'responsavel'::papel_empresa_usuario])
    );
$$;

REVOKE ALL ON FUNCTION public.is_empresa_gestor(uuid, uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.is_empresa_gestor(uuid, uuid) TO authenticated, service_role;

DROP POLICY IF EXISTS "Empresa gestores manage links" ON public.empresa_usuarios;
CREATE POLICY "Empresa gestores manage links" ON public.empresa_usuarios
FOR ALL
TO authenticated
USING (public.has_role(auth.uid(),'admin'::app_role) OR public.is_empresa_gestor(auth.uid(), empresa_user_id))
WITH CHECK (public.has_role(auth.uid(),'admin'::app_role) OR public.is_empresa_gestor(auth.uid(), empresa_user_id));

GRANT EXECUTE ON FUNCTION public.consultor_tem_vinculo_ativo(uuid) TO authenticated, service_role;