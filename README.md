# 📡 RTSP Stream Scanner

> Script em Bash para descobrir, validar e testar câmeras IP com stream **RTSP** na rede local, com interface colorida em terminal. Detecta redes alcançáveis, escaneia a porta 554, extrai URLs RTSP funcionais e verifica se a câmera está exposta à internet.

![Versão](https://img.shields.io/badge/versão-1.0-blue?style=for-the-badge)
![Plataforma](https://img.shields.io/badge/plataforma-Linux-333?style=for-the-badge&logo=linux&logoColor=white)
![Shell](https://img.shields.io/badge/shell-bash-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white)
![Nmap](https://img.shields.io/badge/nmap-usado-black?style=for-the-badge&logo=nmap&logoColor=white)
![Licença](https://img.shields.io/badge/licença-MIT-green?style=for-the-badge)

---

> [!NOTE]
> O **RTSP Stream Scanner** automatiza todo o processo manual de localizar câmeras IP na rede: detecta as redes alcançáveis (local e atrás de NAT via traceroute), escaneia a porta 554, roda os scripts Nmap que descobrem URLs RTSP sem autenticação, valida e reproduz o stream com `ffprobe`/`ffplay` e, por fim, checa se a câmera está exposta externamente.
>
> O script foi pensado para uso em auditorias da própria rede/câmeras, testado no Kali Linux.

> [!WARNING]
> Ferramenta para **fins educacionais e auditoria de redes próprias**. Use apenas em dispositivos e redes para os quais você tem autorização.

---

## 📋 Índice

- [Sobre o Projeto](#-sobre-o-projeto)
- [Funcionalidades](#-funcionalidades)
- [Tecnologias Utilizadas](#-tecnologias-utilizadas)
- [Pré-requisitos](#-pré-requisitos)
- [Estrutura do Projeto](#-estrutura-do-projeto)
- [Configuração e Execução](#️-configuração-e-execução)
- [Uso](#-uso)
- [Atualizar](#-atualizar)
- [Desinstalar](#️-desinstalar)
- [Licença](#-licença)
- [Autor](#-autor)

---

## 🔍 Sobre o Projeto

O **RTSP Stream Scanner** é um script Bash que automatiza a localização e o teste de câmeras IP com stream RTSP na rede, reduzindo um fluxo de vários comandos manuais (`nmap`, `xmlstarlet`, `ffprobe`, `ffplay`, `curl`) a um menu guiado.

O script:

- ✅ Detecta **redes alcançáveis** (local e atrás de NAT, via `traceroute`)
- ✅ Escaneia a **porta 554** (RTSP) em todas as redes detectadas
- ✅ Descobre **URLs RTSP funcionais** (sem autenticação) com scripts do Nmap
- ✅ **Valida e reproduz** o stream com `ffprobe`/`ffplay`
- ✅ Verifica se a câmera está **exposta à internet** (portas 554/80/8899)
- ✅ Permite **confirmar a exposição a partir de outra rede** (ex.: 4G do celular)

---

## ✨ Funcionalidades

- ✅ Checklist de dependências com instalação automática via `apt`
- ✅ Exibição opcional dos comandos manuais equivalentes (modo didático)
- ✅ Detecção de redes alcançáveis (rede local + saltos privados do `traceroute`)
- ✅ Varredura de múltiplas redes na porta 554 com `nmap`
- ✅ Seleção do dispositivo alvo entre os encontrados
- ✅ Descoberta de URLs RTSP com `rtsp-methods`/`rtsp-url-brute`
- ✅ 3 modos de reprodução: com áudio, sem áudio, headless
- ✅ Tempo de visualização configurável (30s, 60s, 300s ou sem limite)
- ✅ Teste de exposição externa via IP público e confirmação trocando de rede Wi-Fi
- ✅ Reconexão automática à rede original ao final do teste

---

## 🛠 Tecnologias Utilizadas

| Tecnologia | Função |
|------------|--------|
| **Bash** | Linguagem de script do projeto |
| **Nmap** | Varredura de porta e descoberta de URLs RTSP |
| **xmlstarlet** | Extração de dados do XML gerado pelo Nmap |
| **ffmpeg** (ffprobe/ffplay) | Validação e reprodução do stream RTSP |
| **NetworkManager** (`nmcli`) | Gerenciamento das conexões Wi-Fi/Ethernet |
| **curl** | Obtenção do IP público |
| **traceroute** | Detecção de redes atrás de NAT |

---

## 📦 Pré-requisitos

- **Sistema operacional:** Linux (testado em **Kali Linux**)
- **Shell:** Bash 4+
- **Privilégios:** acesso a `sudo` (instalação de pacotes, controle de interfaces de rede)
- **Dependências:** `nmap`, `xmlstarlet`, `ffmpeg`, `iproute2`, `network-manager`, `curl`, `traceroute`
  (o próprio script verifica e oferece para instalar as que estiverem faltando)

---

## 📁 Estrutura do Projeto

```text
rtsp-stream-scanner/
├── RTSP_Scanner.sh      # Script principal
├── README.md            # Este arquivo
├── LICENSE
```

---

## ⚙️ Configuração e Execução

### 1️⃣ Clonar o repositório

```bash
git clone https://github.com/jayzonesec-ops/rtsp-stream-scanner.git
cd rtsp-stream-scanner
```

### 2️⃣ Tornar executável

```bash
chmod +x RTSP_Scanner.sh
```

### 3️⃣ Rodar a ferramenta

```bash
./RTSP_Scanner.sh
```

O menu guiado deve abrir no terminal atual.

---

## 📡 Uso

Ao executar o script:

1. Ele verifica e oferece instalar as dependências ausentes.
2. Pergunta se você quer ver os comandos manuais que serão executados.
3. Detecta as redes alcançáveis e escaneia a porta 554 em cada uma.
4. Você escolhe o dispositivo encontrado.
5. O script descobre as URLs RTSP e permite testá-las com ou sem áudio, ou em modo headless.
6. Por fim, verifica (opcionalmente) se a câmera está exposta à internet, com confirmação a partir de outra rede.

---

## 🔄 Atualizar

Para atualizar para a versão mais recente:

```bash
cd rtsp-stream-scanner
git pull
```

---

## 🗑️ Desinstalar

Para remover a ferramenta:

```bash
rm -rf rtsp-stream-scanner
```

---

## 📄 Licença

Este projeto está sob a licença **MIT**. Consulte o arquivo `LICENSE` para mais detalhes.

---

## 👨‍💻 Autor

**JayZoneSec**

- 🐙 GitHub: [@jayzonesec-ops](https://github.com/jayzonesec-ops)
- 📦 Projeto: [RTSP Stream Scanner](https://github.com/jayzonesec-ops/rtsp-stream-scanner)

<p align="center">
  <sub>💻 Built by <a href="https://github.com/jayzonesec-ops">JayZoneSec</a> — Ethical Hacking & Tools 🔐</sub>
</p>
