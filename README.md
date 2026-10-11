# Requirements
- [docker](https://docs.docker.com/engine/install/)
- VS-Code
- [Dev Container Extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)

# Setup

1. Clone the Repo on the level of your workspace root (next to the src folder) 
```bash
git clone git@github.com:autonohm/.devcontainer.git
```

2. Open the workspace root as Folder in VS-Code. A Popup should appear in the bottom right corner, click on 'Reopen in Container'. If the Popup does not show up, open Commands (`ctrl + shift + p`) and run `Dev Containers: Reopen in Coantainer` (You might need to build on the first time)

3. Once inside the Container, run
```
sudo chown -R user .
```
to grant Read and Write access inside the Container (only needed once)

# Important Notice

Packages that are installed inside the container disappear after a Rebuild. So If you are looking to permanently install a package consider adding it to the Dockerfile