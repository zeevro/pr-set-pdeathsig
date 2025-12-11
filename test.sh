#!/bin/bash -e
export UV_NO_PROGRESS=1

python_versions=(3.8 3.9 3.10 3.11 3.12 3.13 3.14 3.15)
test_commands=(
    'uv run --dev'
    'uv run --no-dev'
    'uvx --from .'
    'uv venv && uv pip install . && uv run --no-sync'
    'uv venv && uv pip install -e . && uv run --no-sync'
    'uv build && uvx --from dist/*.tar.gz'
    'uv build && uvx --from dist/*.whl'
    'uv build --sdist && uvx --from dist/*.tar.gz'
    'uv build --wheel && uvx --from dist/*.whl'
)

uv python install ${python_versions[@]}

fail=''
for p in ${python_versions[@]}; do
    export UV_PYTHON=$p
    for c in "${test_commands[@]}"; do
        rm -rf .pdm-build dist .venv
        echo "================================================="
        cmd="$c pr-set-pdeathsig 15 printf '\e[32mOK\e[0m\n'"
        printf '\e[94mTesting "%s" on Python %s...\e[0m\n' "$cmd" $p
        eval $cmd && ret=0 || ret=$?
        if [[ $ret -ne 0 ]]; then
            printf '::error title=Test failed::"%s" returned %d\n' "$cmd" $ret
            printf '\e[31mFAIL\e[0m\n'
            fail=yes
        fi
        echo
    done
done
echo "All done"

[[ -z $fail ]]
