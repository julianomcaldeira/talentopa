DROP POLICY IF EXISTS "Reviews viewable by authenticated" ON public.avaliacoes;
CREATE POLICY "Reviews viewable by parties and staff" ON public.avaliacoes FOR SELECT TO authenticated
USING ((select auth.uid()) IN (avaliador_user_id, avaliado_user_id)
  OR (select public.has_role((select auth.uid()), 'admin'))
  OR (select public.has_role((select auth.uid()), 'empresa'))
  OR (select public.has_role((select auth.uid()), 'canal')));

DROP POLICY IF EXISTS "Portfolio cases viewable by authenticated" ON public.portfolio_cases;
CREATE POLICY "Published cases viewable by companies and channels" ON public.portfolio_cases FOR SELECT TO authenticated
USING (publicado = true AND (
  (select public.has_role((select auth.uid()), 'empresa'))
  OR (select public.has_role((select auth.uid()), 'canal'))));

DROP POLICY IF EXISTS "Skills viewable by authenticated" ON public.consultor_habilidades;
CREATE POLICY "Skills viewable by owner and staff" ON public.consultor_habilidades FOR SELECT TO authenticated
USING ((select auth.uid()) = user_id
  OR (select public.has_role((select auth.uid()), 'admin'))
  OR (select public.has_role((select auth.uid()), 'empresa'))
  OR (select public.has_role((select auth.uid()), 'canal')));

DROP POLICY IF EXISTS "Consultant profiles viewable by authenticated" ON public.consultor_perfil;
CREATE POLICY "Consultant profiles viewable by owner and staff" ON public.consultor_perfil FOR SELECT TO authenticated
USING ((select auth.uid()) = user_id
  OR (select public.has_role((select auth.uid()), 'admin'))
  OR (select public.has_role((select auth.uid()), 'empresa'))
  OR (select public.has_role((select auth.uid()), 'canal')));

DROP POLICY IF EXISTS "Score config viewable by authenticated" ON public.score_config;
CREATE POLICY "Score config viewable by users with a role" ON public.score_config FOR SELECT TO authenticated
USING (EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id = (select auth.uid())));