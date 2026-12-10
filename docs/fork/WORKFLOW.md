# Flujo de trabajo del fork

Adaptado del proceso general de la usuaria (`PLAN-MODE-OCTOPUS`) a un fork de un proyecto
Bash, QML y Lua. Se omiten las partes de JavaScript (pnpm, Husky) y el seguimiento en Trello es opcional.

## Reglas no negociables

1. Nunca se trabaja directamente sobre `main`. Está protegida y exige PR con los 6 checks.
2. Todo `push` de commits nuevos va con su pull request: si la rama no tiene PR, se abre en el mismo paso.
3. Nada se mergea sin autorización explícita posterior a revisar la PR y con el CI en verde.
4. Nunca `git push --force`, `git reset --hard` ni `--no-verify` sin autorización explícita y justificada.
5. No se escriben secretos en el repositorio. El CI escanea el historial con gitleaks.
6. Se usa filesystem para leer y escribir archivos del proyecto.
7. Lo que no se ejecutó no se afirma como probado. Las PR declaran sus limitaciones.

Fórmulas de autorización, por ejemplo: `Autorizo push y PR de la rama ci/algo` y
`Autorizo merge de la PR #N`.

## Ramas y commits

- Nombre de rama: `<tipo>/<descripcion-corta>`, con tipo `feat`, `fix`, `ci`, `docs`, `chore` o `sync`.
- Siempre desde el `main` del fork actualizado.
- Commits pequeños y atómicos, con mensaje en inglés (como el resto del repositorio) en modo imperativo.
- Autor de los commits: `Marian Barba <marianbarba1208@gmail.com>`.
- Los archivos ejecutables conservan su modo (`100755`). El editor puede quitar el bit: se revisa con
  `git diff --summary` antes de commitear.

## Publicar

`git push` por SSH falla en el shell de trabajo. Se usa HTTPS con el token de `gh`, solo por comando:

```bash
git -c credential.helper='!gh auth git-credential' push \
  https://github.com/MarianC-programing/MacShell.git <rama>

gh pr create --repo MarianC-programing/MacShell --base main --head <rama> \
  --title "<titulo>" --body-file <archivo>.md
```

La descripción de la PR incluye: qué cambia y por qué, cómo se verificó, y las limitaciones sin maquillar.

## Verificar antes de abrir la PR

El CI hace lo mismo en GitHub, pero conviene correrlo antes. Los scripts viven en `.github/ci/` y no
escriben en el árbol de trabajo. Desde la raíz del repositorio:

```bash
cat > /tmp/run-ci.sh <<'EOF'
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq >/dev/null 2>&1
apt-get install -y -qq --no-install-recommends shellcheck lua5.4 python3 python3-pyflakes \
  nodejs qt6-declarative-dev-tools git ca-certificates >/dev/null 2>&1
cd /w
for s in shell data qml apt; do echo "######## check-$s"; bash .github/ci/check-$s.sh; echo "-> exit $?"; done
EOF
docker run --rm -v "$PWD:/w" -v /tmp/run-ci.sh:/run-ci.sh debian:trixie bash /run-ci.sh
```

Para validar los workflows: `docker run --rm -v "$PWD:/repo" -w /repo rhysd/actionlint@sha256:b1934ee5f1c509618f2508e6eb47ee0d3520686341fec936f3b79331f9315667`.

Los cambios de comportamiento (QML, Hyprland, instalador) no los cubre el CI. Se prueban a mano
según la lista de F4 en [PLAN.md](PLAN.md) y el resultado se anota en la PR.

## CI

Seis jobs, todos obligatorios: `shell`, `data`, `qml`, `apt-packages`, `secrets` y `workflows`.
Los avisos informativos (shellcheck, pyflakes, `qmllint`, shaders, `.pyc`) no bloquean, pero se
revisan en el resumen de cada ejecución; hoy shellcheck está a 0 (F3.1). Las acciones y las imágenes
de Docker están fijadas por SHA o digest. Dependabot propone las actualizaciones de las acciones.

## Traer cambios de upstream

D2 está resuelta: los merge commits están permitidos en `main`. Procedimiento:

```bash
# 1. Actualizar las copias locales
git fetch origin
git -c credential.helper='!gh auth git-credential' fetch \
  https://github.com/MarianC-programing/MacShell.git main:refs/remotes/fork/main
git switch main && git merge --ff-only fork/main

# 2. ¿Hay algo nuevo?
git rev-list --count main..origin/main      # 0 = nada que traer

# 3. Rama de sincronización y merge (con commit de merge, sin rebase)
git switch -c sync/upstream-<version> main
git merge origin/main                        # resolver conflictos conservando los parches del fork

# 4. Verificar (ver arriba), publicar y abrir la PR hacia main del fork
```

La PR de sincronización se mergea con **merge commit**, no con squash: así los commits de upstream
quedan como ancestros de `main` y la siguiente sincronización solo trae lo nuevo. Un squash perdería
ese ancestro y cada sincronización volvería a chocar con los mismos cambios.

Si hay conflictos, se resuelven a favor de upstream salvo en las líneas que figuran en
[PATCHES.md](PATCHES.md). Después de una sincronización se reejecutan F1.2 (instalador en
contenedor) y, antes de un release, F4.

### Ensayo del procedimiento (F2.1, 2026-12-09)

Se probó una vez con una rama local, sin tocar upstream ni publicar nada:

1. `test/upstream-sync` se creó desde `origin/main` (0.5.3) con un archivo nuevo de prueba.
2. `sync/upstream-0.5.3-rehearsal` se creó desde `main` del fork y se mergeó con `git merge --no-ff`.
3. El commit de merge tiene dos padres; `origin/main` sigue siendo ancestro; el archivo de upstream
   entra en el árbol; los archivos propios del fork (CI, shim, `PATCHES.md`, `install.sh`) siguen
   ahí; el CI local (`shell`, `data`, `qml`, `apt`) pasa.
4. Las ramas y los worktrees de prueba se borraron después.

Limitación: el cambio era sintético y no produjo conflictos. El primer conflicto real se resolverá
al sincronizar, aplicando [PATCHES.md](PATCHES.md), y se repetirá F1.2 si toca `install.sh`.

Alternativa descartada: rebasar los parches sobre upstream. Obliga a reescribir `main`, y la
protección prohíbe el force-push.

## Aviso de cambios en upstream (F2.2)

`.github/workflows/upstream-watch.yml` corre a diario (06:00 UTC) y a mano desde Actions. Si
`0-ss/MacShell` tiene commits que `main` no tiene y no hay un issue abierto, abre uno titulado
«Upstream has new commits» con el recuento, el enlace de comparación y los últimos commits. No
necesita secretos: usa el `GITHUB_TOKEN` con solo `issues: write`, no hace checkout y no usa
acciones.

Para atenderlo: seguir «Traer cambios de upstream» y cerrar el issue al mergear la PR de
sincronización (con `Closes #N` en el cuerpo). Si upstream sigue avanzando con el issue abierto, no
se abre otro; el enlace de comparación del issue muestra el estado actual.

## Actualizar la instalación local

1. Respaldar `~/.config/quickshell/MacShell` y `hyprland.lua` (por ejemplo `cp -a` con fecha).
2. Instalar desde el clon del fork, no desde upstream.
3. Revisar el resultado con la lista de F4.
