# API (FastAPI + systemd)

Criei o ambiente virtual e instalei as dependências:

```bash
cd ~/imovelconta
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
```

O projeto precisa de um `.env` com a `SECRET_KEY`. Como o `.env` não vai para o GitHub, criei um novo no servidor, com uma chave gerada assim:

```bash
python3 -c "import secrets; print(secrets.token_urlsafe(64))"
chmod 600 .env
```

Antes de criar o serviço, testei rodando na mão:

```bash
.venv/bin/python -m uvicorn app.main:app --host 127.0.0.1 --port 8000
```

E de outro terminal:

```bash
curl -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8000/docs
```

Deu 200.

## Serviço

Eu não queria ter que abrir o Uvicorn toda vez que ligasse o servidor, então criei um serviço no systemd. O arquivo que uso está em [config/imovelconta.service](../config/imovelconta.service).

```bash
sudo nano /etc/systemd/system/imovelconta.service
sudo systemctl daemon-reload
sudo systemctl enable --now imovelconta
```

Para conferir:

```bash
systemctl is-active imovelconta
systemctl is-enabled imovelconta
curl -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8000/docs
```

Essa parte não funcionou de primeira. Os erros estão em [problemas.md](problemas.md).

Quando atualizo o código:

```bash
cd ~/imovelconta
git pull
sudo systemctl restart imovelconta
```
