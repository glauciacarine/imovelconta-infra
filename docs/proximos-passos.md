# Próximos passos

Já feito:

- [x] Debian, SSH e firewall
- [x] FastAPI rodando como serviço
- [x] Nginx servindo o Angular e a API
- [x] Migração do banco
- [x] Funcionando na rede local

Fazendo agora:

- [ ] Versão de demonstração com dados fictícios, para poder mostrar sem expor dados reais
- [ ] Domínio na Cloudflare
- [ ] Cloudflare Tunnel, para acessar de fora sem abrir porta no roteador
- [ ] HTTPS

Depois:

- [ ] Agendar o backup no cron e guardar uma cópia fora do servidor
- [ ] Trocar o ambiente para produção no `.env`
- [ ] SSH só com chave, sem senha
- [ ] fail2ban
- [ ] Deploy automático com GitHub Actions
