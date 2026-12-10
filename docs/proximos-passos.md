# Próximos passos

Já feito:

- [x] Debian, SSH e firewall
- [x] FastAPI rodando como serviço
- [x] Nginx servindo o Angular e a API
- [x] Migração do banco
- [x] Funcionando na rede local
- [x] Backup automático no servidor e cópia diária para o notebook
- [x] Limite de tentativas de login no Nginx

Fazendo agora:

- [ ] Versão de demonstração com dados fictícios, para poder mostrar sem expor dados reais
- [ ] Domínio na Cloudflare
- [ ] Cloudflare Tunnel, para acessar de fora sem abrir porta no roteador
- [ ] HTTPS

Depois:

- [ ] Trocar o ambiente para produção no `.env`
- [ ] SSH só com chave, sem senha
- [ ] fail2ban
- [ ] Fixar o IP do servidor (o modem é da operadora e não tenho a senha)
- [ ] Deploy automático com GitHub Actions
