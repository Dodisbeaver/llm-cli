A container for running llm-cli's containerized rootless in a working directory. Sandbox in a sandbox. Tested on wsl 2, ubuntu, arch.

docker build -f Dockerfile -t claude-cli .

docker run -it --rm -v "$PWD":/home/node/workspace --name container-name claude-cli

To update the llms version, use the update script. Then build again.
