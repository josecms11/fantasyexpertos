#!/usr/bin/env bash
# FANTASY EXPERTOS · Ciclo continuo del motor.
# GitHub casi no respeta los cron de cada 5 min, así que una sola corrida trabaja ~5.5 h
# repitiendo el motor cada 5 min, y al terminar se relanza sola (paso "Relevo" del workflow).
set -u
INICIO=$(date +%s); LIMITE=$((330*60)); CADA=300; n=0
git config user.name "fx-bot"; git config user.email "fx-bot@users.noreply.github.com"
while [ $(( $(date +%s) - INICIO )) -lt $LIMITE ]; do
  t0=$(date +%s); n=$((n+1)); echo "::group::Vuelta $n · $(date -u +%FT%TZ)"
  git pull -q --rebase -X theirs origin main || git rebase --abort || true
  timeout 14m node scripts/motor.mjs || echo "::warning::motor falló en la vuelta $n"
  node scripts/imagenes.mjs || echo "imágenes con errores"
  node scripts/paginas.mjs || echo "páginas con errores"
  node scripts/newsletter.mjs || echo "newsletter con errores"
  git add -A data jugador noticia equipo blog en rankings precision liga creadores widget index.html assets/og sitemap.xml robots.txt
  if ! git diff --cached --quiet; then
    git commit -qm "Contenido automático $(date -u +%FT%TZ)"
    for i in 1 2 3; do git pull -q --rebase -X ours origin main && git push -q && break; sleep 5; done
  fi
  echo "::endgroup::"
  espera=$(( CADA - ($(date +%s) - t0) )); [ $espera -gt 0 ] && sleep $espera
done
echo "Ciclo terminado: $n vueltas"
