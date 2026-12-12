# Monitoramento: saber se o site caiu

O servidor é um notebook na minha casa. Se faltar luz ou internet, o site sai do ar e eu só ficaria
sabendo quando alguém reclamasse. Para descobrir antes, uso um monitor gratuito, o
[UptimeRobot](https://uptimerobot.com): ele abre o site a cada 5 minutos e me manda um e-mail
quando ele não responde, e outro quando volta.

## Como configurei

1. Criei uma conta gratuita no UptimeRobot.
2. **New monitor**, tipo **HTTP(s)**.
3. URL: o endereço do site (`https://www.` + o domínio).
4. Intervalo: 5 minutos.
5. Alerta por e-mail.

Ele não precisa de nada instalado no servidor, e a conta gratuita basta para um site.
