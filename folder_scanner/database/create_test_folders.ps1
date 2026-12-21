# =====================================================================
# FoldScanner : creation de faux dossiers d'installation pour tester le scanner
# =====================================================================
# Utilisation (PowerShell) :
#   .\create_test_folders.ps1                       -> dossier par defaut
#   .\create_test_folders.ps1 -Root "D:\TestInstall"
#
# Le dossier par defaut est %USERPROFILE%\FolderScannerTestInstall.
# Dans l'application : page Scan > Parcourir > choisir ce dossier > Lancer le scan.
#
# Les noms de dossiers sont volontairement differents des noms des logiciels :
# le scanner reconnait un logiciel par la STRUCTURE de son dossier, pas par son nom.
# =====================================================================

param(
  [string]$Root = "$env:USERPROFILE\VulnScanTestInstall"
)

$files = @(
  # Apache24 : les 10 chemins de FakeApache 2.4.49
  "Apache24\bin\httpd.exe", "Apache24\conf\httpd.conf",
  "Apache24\modules\mod_ssl.so", "Apache24\modules\mod_rewrite.so",
  "Apache24\htdocs\index.html",

  # ApacheNouveau : les 12 chemins de FakeApache 2.4.51 (version corrigée)
  "ApacheNouveau\bin\httpd.exe", "ApacheNouveau\conf\httpd.conf",
  "ApacheNouveau\modules\mod_ssl.so", "ApacheNouveau\modules\mod_rewrite.so",
  "ApacheNouveau\htdocs\index.html", "ApacheNouveau\conf\security.conf",
  "ApacheNouveau\modules\mod_security_fix.so",

  # ApacheAbime : 2.4.49 avec un fichier en moins (mod_rewrite.so)
  "ApacheAbime\bin\httpd.exe", "ApacheAbime\conf\httpd.conf",
  "ApacheAbime\modules\mod_ssl.so", "ApacheAbime\htdocs\index.html",

  # Nginx : les 8 chemins de FakeNginx 1.18
  "Nginx\sbin\nginx", "Nginx\conf\nginx.conf", "Nginx\html\index.html",

  # Zip : les 6 chemins de FakeZip 19.00
  "Zip\7zfake.exe", "Zip\7zfake.dll", "Zip\Lang\en.txt",
  "Zip\License.txt", "Zip\readme.txt",

  # Documents : sans rapport avec aucune signature
  "Documents\notes.txt"
)

$folders = @(
  "Apache24\logs", "ApacheNouveau\logs", "ApacheAbime\logs",
  "Nginx\logs", "Nginx\modules"
)

foreach ($f in $files)   { New-Item -ItemType File -Force -Path (Join-Path $Root $f) | Out-Null }
foreach ($d in $folders) { New-Item -ItemType Directory -Force -Path (Join-Path $Root $d) | Out-Null }

Write-Host ""
Write-Host "Dossiers de test créés dans : $Root"
Write-Host ""
Write-Host "Résultat attendu du scan (avec seed.sql) :"
Write-Host "  Apache24        FakeApache 2.4.49  vulnérable  100 %  (2 failles critiques)"
Write-Host "  ApacheAbime     FakeApache 2.4.49  vulnérable   90 %  (1 fichier manquant)"
Write-Host "  Nginx           FakeNginx 1.18     vulnérable  100 %  (1 faille élevée)"
Write-Host "  ApacheNouveau   FakeApache 2.4.51  sain        100 %  (la signature la plus longue gagne)"
Write-Host "  Zip             FakeZip 19.00      sain        100 %"
Write-Host "  Documents       inconnu (ignoré)"
