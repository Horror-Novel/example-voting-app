#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
image_id_file=$(mktemp)
container_id=''

cleanup() {
    local status=$?
    if [[ -n "$container_id" ]]; then
        if (( status != 0 )); then
            docker inspect --format 'Container state={{.State.Status}} exit={{.State.ExitCode}}' "$container_id" >&2 || true
            docker logs --tail 100 "$container_id" >&2 || true
        fi
        docker rm --force "$container_id" >/dev/null || status=1
    fi
    rm -f -- "$image_id_file"
    exit "$status"
}
trap cleanup EXIT

docker build --iidfile "$image_id_file" --file ./vote/Dockerfile ./vote
image_id=$(<"$image_id_file")
container_id=$(docker create --publish 127.0.0.1::80 "$image_id")
docker start "$container_id" >/dev/null
address=$(docker port "$container_id" 80/tcp)
url="http://$address/"
printf 'Testing GET %s against image %s\n' "$url" "$image_id"

deadline=$((SECONDS + 30))
while (( SECONDS < deadline )); do
    if status=$(curl --silent --show-error --noproxy '*' --max-time 2 \
        --output /dev/null --write-out '%{http_code}' "$url"); then
        printf 'GET / -> HTTP %s\n' "$status"
        if [[ "$status" == 200 ]]; then
            exit 0
        fi
    fi
    sleep 1
done

printf 'GET / did not return HTTP 200 within the readiness window.\n' >&2
exit 1
