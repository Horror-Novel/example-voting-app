# Example Voting App

A simple distributed application running across multiple Docker containers.

## Pull-request check for the vote image

**Vote image serves GET /** builds the final stage of `vote/Dockerfile` with
`vote/` as its context. It starts that image, publishes port 80 to an available
loopback port, and retries `GET /` for 30 seconds with a two-second limit per
request. Only HTTP 200 passes. On failure the check prints the container state
and recent logs before removing the container. A passing run verifies that the
root page is served. Vote submission and the Redis-backed flow are outside its scope.

To rerun locally from this checkout, use Bash, curl, and Docker with a Linux
container engine. To rerun on GitHub, use **Re-run jobs** on the Actions run.

```bash
bash scripts/vote-smoke.sh
```

The baseline is `63e9150ca17af4ed05880d4245e486481f73fcb4`. The
[`assessment-ci-submission` tag](https://github.com/Horror-Novel/example-voting-app/tree/assessment-ci-submission)
identifies the final PR head. The hosted check used `ubuntu-24.04`, checkout
v6.0.3, Git 2.56.1, Docker client and server 28.0.4, Bash 5.2.21, and curl
8.5.0. Each run logs its exact tool versions, PR head, and checked-out merge
commit. [Pull request and checks](https://github.com/Horror-Novel/example-voting-app/pull/1/checks).

A local run returned HTTP 200. A disposable copy that returned HTTP 503
failed as expected, printed the container logs, and removed the test container.

## Getting started

Download [Docker Desktop](https://www.docker.com/products/docker-desktop) for Mac or Windows. [Docker Compose](https://docs.docker.com/compose) will be automatically installed. On Linux, make sure you have the latest version of [Compose](https://docs.docker.com/compose/install/).

This solution uses Python, Node.js, .NET, with Redis for messaging and Postgres for storage.

Run in this directory to build and run the app:

```shell
docker compose up
```

The `vote` app will be running at [http://localhost:8080](http://localhost:8080), and the `results` will be at [http://localhost:8081](http://localhost:8081).

Alternately, if you want to run it on a [Docker Swarm](https://docs.docker.com/engine/swarm/), first make sure you have a swarm. If you don't, run:

```shell
docker swarm init
```

Once you have your swarm, in this directory run:

```shell
docker stack deploy --compose-file docker-stack.yml vote
```

## Run the app in Kubernetes

The folder k8s-specifications contains the YAML specifications of the Voting App's services.

Run the following command to create the deployments and services. Note it will create these resources in your current namespace (`default` if you haven't changed it.)

```shell
kubectl create -f k8s-specifications/
```

The `vote` web app is then available on port 31000 on each host of the cluster, the `result` web app is available on port 31001.

To remove them, run:

```shell
kubectl delete -f k8s-specifications/
```

## Architecture

![Architecture diagram](architecture.excalidraw.png)

* A front-end web app in [Python](/vote) which lets you vote between two options
* A [Redis](https://hub.docker.com/_/redis/) which collects new votes
* A [.NET](/worker/) worker which consumes votes and stores them in…
* A [Postgres](https://hub.docker.com/_/postgres/) database backed by a Docker volume
* A [Node.js](/result) web app which shows the results of the voting in real time

## Notes

The voting application only accepts one vote per client browser. It does not register additional votes if a vote has already been submitted from a client.

This isn't an example of a properly architected perfectly designed distributed app... it's just a simple
example of the various types of pieces and languages you might see (queues, persistent data, etc), and how to
deal with them in Docker at a basic level.
