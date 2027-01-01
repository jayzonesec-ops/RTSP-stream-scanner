# RTSP Stream Scanner Tool — JayZoneSec v1.0

Ferramenta educacional para descoberta e teste de streams RTSP (porta 554) em redes locais, disponível para **Linux** e **Windows**.

> **Aviso legal:** uso exclusivamente educacional e em redes próprias ou com autorização explícita. O uso indevido é de responsabilidade do usuário.

## 📥 Download

Baixe apenas a versão do seu sistema operacional (não é necessário clonar o repositório inteiro). Cada zip já contém o `README.md` da respectiva versão com os requisitos, dependências e instruções de execução.

### 🐧 Linux

Pelo navegador: **[rtsp-scanner-linux.zip](https://github.com/jayzonesec-ops/RTSP-stream-scanner/releases/latest/download/rtsp-scanner-linux.zip)**

Ou pelo terminal, com `wget`:

```bash
wget https://github.com/jayzonesec-ops/RTSP-stream-scanner/releases/latest/download/rtsp-scanner-linux.zip
unzip rtsp-scanner-linux.zip -d rtsp-scanner-linux
```

Ou com `curl`:

```bash
curl -LO https://github.com/jayzonesec-ops/RTSP-stream-scanner/releases/latest/download/rtsp-scanner-linux.zip
unzip rtsp-scanner-linux.zip -d rtsp-scanner-linux
```

> Se faltar o `unzip`: `sudo apt install unzip -y`

### 🪟 Windows

Pelo navegador: **[rtsp-scanner-windows.zip](https://github.com/jayzonesec-ops/RTSP-stream-scanner/releases/latest/download/rtsp-scanner-windows.zip)**

Ou pelo PowerShell:

```powershell
Invoke-WebRequest -Uri "https://github.com/jayzonesec-ops/RTSP-stream-scanner/releases/latest/download/rtsp-scanner-windows.zip" -OutFile "rtsp-scanner-windows.zip"
Expand-Archive rtsp-scanner-windows.zip -DestinationPath rtsp-scanner-windows
```

> `curl` também funciona no Windows (vem nativo desde o Windows 10), mas use `curl.exe` explicitamente — o `curl` sozinho no PowerShell é só um apelido para o `Invoke-WebRequest` acima, com sintaxe diferente:
> ```powershell
> curl.exe -LO https://github.com/jayzonesec-ops/RTSP-stream-scanner/releases/latest/download/rtsp-scanner-windows.zip
> Expand-Archive rtsp-scanner-windows.zip -DestinationPath rtsp-scanner-windows
> ```

## O que a ferramenta faz

1. Verifica dependências do sistema.
2. Detecta redes internas alcançáveis (rede local + saltos privados via traceroute).
3. Escaneia a porta 554 nas redes encontradas e lista dispositivos com IP, MAC e rede de origem.
4. Descobre URLs RTSP expostas (sem autenticação) com os scripts NSE `rtsp-methods` e `rtsp-url-brute`.
5. Valida o stream com `ffprobe` e reproduz com `ffplay` ou VLC (com áudio, sem áudio ou headless).
6. Verifica exposição externa contra o IP público, explicando o efeito de NAT loopback.
7. Oferece troca de rede Wi-Fi para confirmar o teste externo e restaura a rede original ao final.

## Estrutura do repositório

```text
.
├── LICENCE
├── Linux
│   ├── README.md
│   └── rtsp-scanner.sh
├── README.md
└── Windows
    ├── README.md
    ├── rtsp-scanner5.ps1
    └── rtsp-scanner.bat
```

## 🔄 Atualizar

Baixe o zip mais recente da sua versão (links acima) e substitua a pasta antiga pelo conteúdo novo.

## 🗑️ Desinstalar

Basta apagar a pasta onde a ferramenta foi extraída.

## 📄 Licença

Este projeto está sob a licença **MIT**. Consulte o arquivo `LICENCE` para mais detalhes.

## 👨‍💻 Autor

**JayZoneSec**

- 🐙 GitHub: [@jayzonesec-ops](https://github.com/jayzonesec-ops)
- 📦 Projeto: [RTSP Stream Scanner](https://github.com/jayzonesec-ops/RTSP-stream-scanner)

<p align="center">
  <sub>💻 Built by <a href="https://github.com/jayzonesec-ops">JayZoneSec</a> — Ethical Hacking & Tools 🔐</sub>
</p>
