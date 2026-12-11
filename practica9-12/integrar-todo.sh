#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
bash practica9-12/integrar.sh
bash practica9-12/integrar-universidad.sh
bash practica9-12/integrar-sismos.sh
echo '=== INTEGRACION DE LOS TRES PROYECTOS COMPLETA ==='
