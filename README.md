A container for running claude-cli containerized rootless in a working directory. Sandbox in a sandbox. Tested on wsl 2.

docker build -f Dockerfile -t claude-cli .

docker run -it --rm -v "$PWD":/home/node/workspace --name container-name claude-cli

To update gemini version, use script the script. Then build again.
