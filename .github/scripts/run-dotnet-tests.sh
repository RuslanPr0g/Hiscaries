#!/usr/bin/env bash
# Runs every test project matching a suffix (Tests | IntegrationTests) and
# writes one TRX file per project. All projects run even if one fails.
set -uo pipefail

suffix="${1:?usage: run-dotnet-tests.sh <Tests|IntegrationTests> <results-dir>}"
results_dir="${2:?usage: run-dotnet-tests.sh <Tests|IntegrationTests> <results-dir>}"

case "$suffix" in
  Tests | IntegrationTests) ;;
  *) echo "::error::Unknown test suffix '$suffix'"; exit 2 ;;
esac

shopt -s nullglob
projects=(Hiscary.*."$suffix"/*."$suffix".csproj)

if [ "${#projects[@]}" -eq 0 ]; then
  echo "::error::No *.$suffix projects found in $PWD"
  exit 1
fi

failed=0
for project in "${projects[@]}"; do
  name="$(basename "$project" .csproj)"
  echo "::group::$name"
  if ! dotnet test "$project" --logger "trx;LogFileName=$name.trx" --results-directory "$results_dir"; then
    failed=1
    echo "::error::$name failed"
  fi
  echo "::endgroup::"
done

exit "$failed"
