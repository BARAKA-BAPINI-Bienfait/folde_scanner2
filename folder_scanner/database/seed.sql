-- =====================================================================
-- FolderScanner : données de test (à exécuter APRÈS schema.sql)
-- =====================================================================
-- Crée trois logiciels fictifs, quatre versions, leurs signatures
-- (listes de chemins) et leurs failles, pour tester le scanner avec de
-- simples dossiers. Le script peut être relancé sans erreur.
--
--   Logiciel     Version  Chemins  Failles
--   FakeApache   2.4.49   10       CVE-2021-41773 (critique), CVE-2021-42013 (critique)
--   FakeApache   2.4.51   12       aucune (version corrigée : les 10 chemins de la
--                                  2.4.49 + 2 nouveaux)
--   FakeNginx    1.18     8        CVE-2021-23017 (élevée)
--   FakeZip      19.00    6        aucune
--
-- Les identifiants CVE sont des exemples pour des logiciels fictifs.
-- Supabase > SQL Editor > New query > coller > Run.
-- =====================================================================

begin;

-- 1. Les logiciels
insert into public.softwares (name, vendor) values
  ('FakeApache', 'Fake Foundation'),
  ('FakeNginx',  'Fake Foundation'),
  ('FakeZip',    'Fake Software')
on conflict (name) do nothing;

-- 2. Leurs versions
insert into public.software_versions (software_id, version)
select s.id, v.version
from (values
  ('FakeApache', '2.4.49'),
  ('FakeApache', '2.4.51'),
  ('FakeNginx',  '1.18'),
  ('FakeZip',    '19.00')
) as v(name, version)
join public.softwares s on s.name = v.name
on conflict (software_id, version) do nothing;

-- 3. Une signature (en-tête) par version
insert into public.signatures (version_id)
select ver.id
from (values
  ('FakeApache', '2.4.49'),
  ('FakeApache', '2.4.51'),
  ('FakeNginx',  '1.18'),
  ('FakeZip',    '19.00')
) as v(name, version)
join public.softwares s on s.name = v.name
join public.software_versions ver on ver.software_id = s.id and ver.version = v.version
on conflict (version_id) do nothing;

-- 4. Les chemins de chaque signature
--    (relatifs au dossier du logiciel, séparateur « / », sans « / » au début)
insert into public.signature_entries (signature_id, path, type)
select sig.id, e.path, e.type
from (values
  -- FakeApache 2.4.49 : 10 chemins
  ('FakeApache', '2.4.49', 'bin',                         'folder'),
  ('FakeApache', '2.4.49', 'bin/httpd.exe',               'file'),
  ('FakeApache', '2.4.49', 'conf',                        'folder'),
  ('FakeApache', '2.4.49', 'conf/httpd.conf',             'file'),
  ('FakeApache', '2.4.49', 'modules',                     'folder'),
  ('FakeApache', '2.4.49', 'modules/mod_ssl.so',          'file'),
  ('FakeApache', '2.4.49', 'modules/mod_rewrite.so',      'file'),
  ('FakeApache', '2.4.49', 'logs',                        'folder'),
  ('FakeApache', '2.4.49', 'htdocs',                      'folder'),
  ('FakeApache', '2.4.49', 'htdocs/index.html',           'file'),
  -- FakeApache 2.4.51 : les 10 mêmes + 2 nouveaux = 12 chemins
  ('FakeApache', '2.4.51', 'bin',                         'folder'),
  ('FakeApache', '2.4.51', 'bin/httpd.exe',               'file'),
  ('FakeApache', '2.4.51', 'conf',                        'folder'),
  ('FakeApache', '2.4.51', 'conf/httpd.conf',             'file'),
  ('FakeApache', '2.4.51', 'modules',                     'folder'),
  ('FakeApache', '2.4.51', 'modules/mod_ssl.so',          'file'),
  ('FakeApache', '2.4.51', 'modules/mod_rewrite.so',      'file'),
  ('FakeApache', '2.4.51', 'logs',                        'folder'),
  ('FakeApache', '2.4.51', 'htdocs',                      'folder'),
  ('FakeApache', '2.4.51', 'htdocs/index.html',           'file'),
  ('FakeApache', '2.4.51', 'conf/security.conf',          'file'),
  ('FakeApache', '2.4.51', 'modules/mod_security_fix.so', 'file'),
  -- FakeNginx 1.18 : 8 chemins
  ('FakeNginx',  '1.18',   'sbin',                        'folder'),
  ('FakeNginx',  '1.18',   'sbin/nginx',                  'file'),
  ('FakeNginx',  '1.18',   'conf',                        'folder'),
  ('FakeNginx',  '1.18',   'conf/nginx.conf',             'file'),
  ('FakeNginx',  '1.18',   'html',                        'folder'),
  ('FakeNginx',  '1.18',   'html/index.html',             'file'),
  ('FakeNginx',  '1.18',   'logs',                        'folder'),
  ('FakeNginx',  '1.18',   'modules',                     'folder'),
  -- FakeZip 19.00 : 6 chemins
  ('FakeZip',    '19.00',  '7zfake.exe',                  'file'),
  ('FakeZip',    '19.00',  '7zfake.dll',                  'file'),
  ('FakeZip',    '19.00',  'Lang',                        'folder'),
  ('FakeZip',    '19.00',  'Lang/en.txt',                 'file'),
  ('FakeZip',    '19.00',  'License.txt',                 'file'),
  ('FakeZip',    '19.00',  'readme.txt',                  'file')
) as e(name, version, path, type)
join public.softwares s         on s.name = e.name
join public.software_versions v on v.software_id = s.id and v.version = e.version
join public.signatures sig      on sig.version_id = v.id
on conflict (signature_id, path) do nothing;

-- 5. Les failles
insert into public.vulnerabilities (cve_id, severity, description) values
  ('CVE-2021-41773', 'critical',
   'Traversée de répertoire et exécution de code à distance via normalisation d''URL non sécurisée.'),
  ('CVE-2021-42013', 'critical',
   'Contournement du correctif de traversée de chemin permettant la lecture de fichiers arbitraires.'),
  ('CVE-2021-23017', 'high',
   'Erreur dans le résolveur DNS pouvant provoquer un plantage du serveur.')
on conflict (cve_id) do nothing;

-- 6. Quelle version est touchée par quelle faille
insert into public.version_vulnerabilities (version_id, vulnerability_id)
select v.id, vu.id
from (values
  ('FakeApache', '2.4.49', 'CVE-2021-41773'),
  ('FakeApache', '2.4.49', 'CVE-2021-42013'),
  ('FakeNginx',  '1.18',   'CVE-2021-23017')
) as l(name, version, cve)
join public.softwares s         on s.name = l.name
join public.software_versions v on v.software_id = s.id and v.version = l.version
join public.vulnerabilities vu  on vu.cve_id = l.cve
on conflict (version_id, vulnerability_id) do nothing;

commit;

-- Vérification : nombre de chemins et de failles par version
-- (attendu : 10 / 2, 12 / 0, 8 / 1, 6 / 0)
select s.name, v.version,
       (select count(*) from public.signature_entries e
         where e.signature_id = sig.id) as chemins,
       (select count(*) from public.version_vulnerabilities vv
         where vv.version_id = v.id) as failles
from public.signatures sig
join public.software_versions v on v.id = sig.version_id
join public.softwares s on s.id = v.software_id
order by s.name, v.version;
