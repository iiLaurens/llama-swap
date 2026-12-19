# llama-swap + Docker CLI

Extends [`ghcr.io/mostlygeek/llama-swap`](https://github.com/mostlygeek/llama-swap) with the
static Docker CLI so model entries can launch sibling containers.

Built from upstream's immutable `v<llama-swap>-cuda13-b<llama.cpp build>` tags (currently
`v284-cuda13-b13449`, i.e. llama-swap v284 + llama.cpp build b13449 on CUDA 13),
resolved automatically from the newest one. Images:

```
ghcr.io/iilaurens/llama-swap:latest
ghcr.io/iilaurens/llama-swap:v284-cuda13-b13449-docker-cli
ghcr.io/iilaurens/llama-swap:v284-docker-cli
```

Note: llama.cpp's *tagged releases* are semantic (`v0.5.0`), but llama-swap images
are built from llama.cpp **master builds**, identified by build number (`b11371`) —
which is what the tag and the base image's `org.opencontainers.image.version` use.

A weekly rebuild picks up new upstream tags; scheduled/manual runs **skip** when that
tag is already published. Manual dispatch can pin a tag, bump the Docker CLI version,
or `force` a rebuild.

## Use

Run it with the Docker socket, and give llama-swap and the model containers a shared
network (host networking is simplest — the spawned container publishes its port on the
host, and llama-swap's `127.0.0.1:${PORT}` reaches it):

```sh
docker run --rm -it \
  --network=host \
  --gpus all \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v /path/to/config.yaml:/app/config.yaml \
  ghcr.io/iilaurens/llama-swap:latest
```

Model entries then use `cmd`/`cmdStop` as in llama-swap's docs:

```yaml
  qwen3.8-flash-next-ud-iq4_xs:
    cmd: >
      docker run --rm --init --name ${MODEL_ID} --gpus all ...
      -v /path/to/data:/data ghcr.io/iilaurens/strata-image-builder:latest
    cmdStop: docker stop -t 30 ${MODEL_ID}
```

If you can't use host networking, point llama-swap at the host instead
(`--add-host=host.docker.internal:host-gateway` and `host.docker.internal:${PORT}`).
