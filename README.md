# RTSP Stream Scanner Tool — JayZoneSec v1.0

Ferramenta educacional para descoberta e teste de streams RTSP (porta 554) em redes locais, disponível para **Linux** e **Windows**.

> **Aviso legal:** uso exclusivamente educacional e em redes próprias ou com autorização explícita. O uso indevido é de responsabilidade do usuário.

## Versões disponíveis

- **[Linux](./linux)** — implementação em Bash, voltada para distribuições como Kali/Debian.
- **[Windows](./windows)** — implementação em PowerShell, voltada para Windows 10/11.

Cada versão possui seu próprio `README.md` com requisitos, dependências e instruções de execução. Consulte o guia da pasta correspondente ao seu sistema antes de rodar a ferramenta.

## O que a ferramenta faz

1. Verifica dependências do sistema.
2. Detecta redes internas alcançáveis (rede local + saltos privados via traceroute).
3. Escaneia a porta 554 nas redes encontradas e lista dispositivos com IP, MAC e rede de origem.
4. Descobre URLs RTSP válidas com os scripts NSE `rtsp-methods` e `rtsp-url-brute`.
5. Valida o stream com `ffprobe` e reproduz com `ffplay` ou VLC (com áudio, sem áudio ou headless).
6. Verifica exposição externa contra o IP público, explicando o efeito de NAT loopback.
7. Oferece troca de rede Wi-Fi para confirmar o teste externo e restaura a rede original ao final.

## Estrutura do repositório

```text
.
├── LICENSE
├── README.md
├── linux/
│   ├── README.md
│   └── rtsp-scanner.sh
└── windows/
    ├── README.md
    ├── rtsp-scanner.bat
    └── rtsp-scanner.ps1
```

## Licença

Veja o arquivo [LICENSE](./LICENSE).
