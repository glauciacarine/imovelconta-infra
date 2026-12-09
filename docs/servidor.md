# Servidor

Instalei o Debian 13 (amd64). No começo instalei com interface gráfica, mas depois removi, porque não ia usar e só gastava memória. Deixei o sistema iniciando direto no modo texto:

```bash
sudo systemctl set-default multi-user.target
```

## SSH

Depois de instalar o SSH, passei a fazer quase tudo do meu notebook, sem precisar ficar no servidor.

```bash
sudo apt install openssh-server
```

Para descobrir o IP do servidor na rede:

```bash
hostname -I
```

## Firewall

Liberei só o SSH e o HTTP. A porta 8000 da API não fica aberta, porque quem fala com a API é o Nginx.

```bash
sudo apt install ufw
sudo ufw allow OpenSSH
sudo ufw allow 'Nginx HTTP'
sudo ufw enable
```

## Pacotes e projeto

```bash
sudo apt update
sudo apt install nginx python3 python3-venv python3-pip git
cd ~
git clone https://github.com/glauciacarine/imovelconta.git
```
