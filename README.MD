# My Ansible Roles

This project holds mutiple ansible roles


## Getting started

Build one of the Dockerfiles below to run this project through it

```
docker build -t ansible-py3- -f Dockerfile.py3.9 .

docker run -ti --rm -v $(pwd):/apps -w /apps ansible-py3-6 sh
```
* **this ansible version does not support vsphere dynamic inventory**
or 
```
docker build -t ansible-py3-12 -f Dockerfile.py3.12 .
# run you ansible task 
docker run -ti --rm -v $(pwd):/apps -w /apps ansible-py3-12 ./exec.sh
# or jump inside the container
docker run -ti --rm -v $(pwd):/apps -w /apps ansible-py3-12 sh

# you can also map your own ssh keys
docker run -ti --rm -v ~/.ssh:/root/.ssh:ro -v $(pwd):/apps -w /apps ansible-py3-12 ./exec.sh
```

### Dockerfile

Docker is used here in exchange of the local ansible installation and the usage of the python venv to manage diffenrent installarion and depency management.

### exec.sh

it is a simple bash file to make easy choose inventary and the role you want to execute.