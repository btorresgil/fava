#!/bin/sh
set -eu
image=$1
fixture=$(mktemp -d)
container=
cleanup() {
    if [ -n "$container" ]; then docker rm -f "$container" >/dev/null; fi
    rm -rf "$fixture"
}
trap cleanup EXIT
printf '%s\n' 'option "title" "Oasis Fava smoke test"' 'option "operating_currency" "USD"' '2025-01-01 open Assets:Cash USD' > "$fixture/main.beancount"
container=$(docker run --detach --network none --mount "type=bind,src=$fixture,dst=/ledger,readonly" -e BEANCOUNT_FILE=/ledger/main.beancount "$image")
if ! docker exec -i "$container" python - <<'PY'
import importlib.metadata as metadata
import time
from urllib.error import URLError
from urllib.request import urlopen

assert metadata.version('beancount_reds_plugins') == '0.4.0'
for attempt in range(30):
    try:
        with urlopen('http://127.0.0.1:5000/', timeout=2) as response:
            assert b'Oasis Fava smoke test' in response.read()
        break
    except URLError as error:
        if not isinstance(error.reason, ConnectionRefusedError) or attempt == 29:
            raise
        time.sleep(1)
print(f"Fava {metadata.version('fava')}: synthetic ledger served; Reds plugin package present")
PY
then
    docker logs "$container" >&2
    exit 1
fi
