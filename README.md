# Instaladores da TV CinePlay

Cada instalação é **uma linha**: copie e cole no terminal da VPS, como root.
Troque `SEU-boldlanejeans-dot` pelo seu usuário do GitHub.

Estes arquivos não têm senha nem chave. Tokens, senhas e chaves são criados na hora, dentro de cada VPS.

## VPS do ffplayout

**Ponte** (entrega a programação para o site):
```
curl -fsSL https://raw.githubusercontent.com/SEU-boldlanejeans-dot/tv-cineplay-instaladores/main/instalar-ponte.sh | bash
```

**Backup local** (todo dia às 04:00, guarda os 7 últimos em /root/backups):
```
curl -fsSL https://raw.githubusercontent.com/SEU-boldlanejeans-dot/tv-cineplay-instaladores/main/instalar-backup-ffplayout.sh | bash
```

**Backup no GitHub** (criptografado, num repositório PRIVADO separado):
```
curl -fsSL https://raw.githubusercontent.com/SEU-boldlanejeans-dot/tv-cineplay-instaladores/main/instalar-backup-github.sh | bash
```

## VPS do site (aaPanel)

**1. Arquivos do site:**
```
curl -fsSL https://raw.githubusercontent.com/SEU-boldlanejeans-dot/tv-cineplay-instaladores/main/instalar-site.sh | bash
```

**2. Site rodando como serviço** (depois, no aaPanel: site com Reverse proxy para `http://127.0.0.1:5000`):
```
curl -fsSL https://raw.githubusercontent.com/SEU-boldlanejeans-dot/tv-cineplay-instaladores/main/instalar-servico-site.sh | bash
```

## VPS nova (restaurar tudo do backup)
Instale o ffplayout 2.10 e rode:
```
curl -fsSL https://raw.githubusercontent.com/SEU-boldlanejeans-dot/tv-cineplay-instaladores/main/restaurar-rapido.sh | bash
```
