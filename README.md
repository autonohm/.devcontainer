# Requirements
- [docker](https://docs.docker.com/engine/install/)
- VS-Code
- [Dev Container Extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)

# Setup

1. Clone the Repo on the level of your workspace root (next to the src folder) 
```bash
git clone git@github.com:autonohm/.devcontainer.git
```

2. Switch to the branch with the desired Version
```bash
cd .devcontainer
git switch <branch_name>
```

3. Change the `UID` and `GID` Environment variables at the top of the [Dockerfile](./Dockerfile)to the ones of your user (check with `id` command)

4. Open the workspace root as Folder in VS-Code. A Popup should appear in the bottom right corner, click on 'Reopen in Container'. If the Popup does not show up, open Commands (`ctrl + shift + p`) and run `Dev Containers: Reopen in Container` (You might need to build on the first time)

5. On the Host, run:
```bash
xhost +local:docker
```
this grants the container access to open windows like rviz  
**this has to be executed every time you log in** so consider adding it to startup scripts

# Important Notice

Packages that are installed inside the container disappear after a Rebuild. So If you are looking to permanently install a package consider adding it to the Dockerfile
