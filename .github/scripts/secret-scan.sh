#!/usr/bin/env bash
# Varredura de segredos (VOG-23): roda o gitleaks nos commits entre <base> e HEAD
# e falha se algum deles trouxer uma chave, senha ou token.
#
# Uso:  .github/scripts/secret-scan.sh origin/main
#
# Falso positivo: acrescente `# gitleaks:allow` (ou `// gitleaks:allow`) no fim
# da linha, ou uma regra em .gitleaks.toml. Nunca apague o achado sem olhar.
set -euo pipefail

VERSION="8.30.1"
SHA256="551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb"
BASE="${1:?informe a ref base, ex.: origin/main}"

dir="$(mktemp -d)"
trap 'rm -rf "$dir"' EXIT

curl -fsSL -o "$dir/gitleaks.tar.gz" \
  "https://github.com/gitleaks/gitleaks/releases/download/v${VERSION}/gitleaks_${VERSION}_linux_x64.tar.gz"
echo "${SHA256}  $dir/gitleaks.tar.gz" | sha256sum -c --quiet -
tar -xzf "$dir/gitleaks.tar.gz" -C "$dir" gitleaks

"$dir/gitleaks" git . \
  --no-banner \
  --redact \
  --config .gitleaks.toml \
  --log-opts="${BASE}..HEAD"
