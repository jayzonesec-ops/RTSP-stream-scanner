#!/bin/bash

# ==========================================
# Cores ANSI
# ==========================================
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
BOLD='\033[1m'
RESET='\033[0m'

# ==========================================
# Banner
# ==========================================
print_banner() {
  echo -e "${CYAN}═════════════════════════════════════════════════${RESET}"
  echo -e "${BOLD}${MAGENTA}        RTSP Stream Scanner Tool${RESET}"
  echo -e "${BOLD}${YELLOW}             JayZoneSec${RESET}"
  echo -e "${BOLD}${GREEN}               v1.0${RESET}"
  echo -e "${CYAN}═════════════════════════════════════════════════${RESET}"
  echo -e "${YELLOW}       For Educational Purposes Only${RESET}"
  echo -e "${CYAN}═════════════════════════════════════════════════${RESET}"
  echo
}

# ==========================================
# Verificação de dependências (checklist)
# ==========================================
check_dependencies() {
  echo -e "${CYAN}=========================================${RESET}"
  echo -e "${BOLD}${MAGENTA}   Verificando dependências...${RESET}"
  echo -e "${CYAN}=========================================${RESET}"

  declare -A PKG_MAP=(
    [nmap]="nmap"
    [xmlstarlet]="xmlstarlet"
    [ffplay]="ffmpeg"
    [ffprobe]="ffmpeg"
    [ip]="iproute2"
    [nmcli]="network-manager"
    [curl]="curl"
    [traceroute]="traceroute"
  )

  local missing_pkgs=()

  for cmd in "${!PKG_MAP[@]}"; do
    if command -v "$cmd" &>/dev/null; then
      echo -e "  ${GREEN}[✔]${RESET} $cmd ${GREEN}(instalado)${RESET}"
    else
      echo -e "  ${RED}[✘]${RESET} $cmd ${RED}(ausente)${RESET}"
      missing_pkgs+=("${PKG_MAP[$cmd]}")
    fi
  done

  echo -e "${CYAN}=========================================${RESET}"
  echo

  if [ ${#missing_pkgs[@]} -gt 0 ]; then
    echo -e "${YELLOW}[!]${RESET} Dependências ausentes: ${RED}${missing_pkgs[*]}${RESET}"
    read -p "$(echo -e "${CYAN}[?]${RESET} Deseja instalar agora? [S/n]: ")" INSTALL_OPTION
    case "$INSTALL_OPTION" in
      [Ss]*|"")
        echo -e "${CYAN}[*]${RESET} Instalando dependências via apt..."
        sudo apt update -qq
        sudo apt install -y "${missing_pkgs[@]}"
        if [ $? -eq 0 ]; then
          echo -e "${GREEN}[+]${RESET} Dependências instaladas com sucesso!"
        else
          echo -e "${RED}[-]${RESET} Falha na instalação. Verifique manualmente."
          exit 1
        fi
        ;;
      [Nn]*)
        echo -e "${RED}[-]${RESET} Instalação cancelada pelo usuário. Abortando..."
        exit 1
        ;;
      *)
        echo -e "${YELLOW}[!]${RESET} Opção inválida. Abortando..."
        exit 1
        ;;
    esac
  else
    echo -e "${GREEN}[+]${RESET} Todas as dependências estão instaladas!"
  fi
  echo
  sleep 1
}

# ==========================================
# Mostrar comandos utilizados pela ferramenta
# ==========================================
show_manual_commands() {
  clear
  print_banner
  echo -e "${BOLD}${CYAN}   Comandos utilizados por esta ferramenta (modo manual)${RESET}"
  echo -e "${CYAN}═════════════════════════════════════════════════════════${RESET}"
  echo
  echo -e "${YELLOW}[1]${RESET} Descobrir redes alcançáveis:"
  echo -e "    ${GREEN}ip route${RESET}"
  echo -e "    ${GREEN}traceroute -m 5 -n -w 1 8.8.8.8${RESET}"
  echo
  echo -e "${YELLOW}[2]${RESET} Escanear dispositivos com porta 554 aberta:"
  echo -e "    ${GREEN}nmap -p 554 --open -T4 --max-retries 2 -Pn [ip/24]${RESET}"
  echo -e "    ${GREEN}nmap -sn -T3 [ip/24]${RESET}   ${CYAN}# ping sweep em redes atrás de NAT${RESET}"
  echo
  echo -e "${YELLOW}[3]${RESET} Descobrir URLs RTSP:"
  echo -e "    ${GREEN}nmap -p 554 --script rtsp-methods,rtsp-url-brute -oX [arquivo.xml] [ip]${RESET}"
  echo -e "    ${GREEN}xmlstarlet sel -t -v \"//table[@key='discovered']/elem\" [arquivo.xml]${RESET}"
  echo
  echo -e "${YELLOW}[4]${RESET} Validar e reproduzir o stream:"
  echo -e "    ${GREEN}ffprobe -rtsp_transport tcp -v quiet -print_format json -show_streams [url_rtsp]${RESET}"
  echo -e "    ${GREEN}ffplay -rtsp_transport tcp -autoexit -loglevel warning [url_rtsp]${RESET}"
  echo
  echo -e "${YELLOW}[5]${RESET} Verificar exposição externa:"
  echo -e "    ${GREEN}curl -s ifconfig.me${RESET}"
  echo -e "    ${GREEN}nmap -p 554,80,8899 -Pn -T4 --max-retries 2 [ip_publico]${RESET}"
  echo
  echo -e "${YELLOW}[6]${RESET} Trocar de rede Wi-Fi para confirmar o teste externo:"
  echo -e "    ${GREEN}nmcli device wifi list${RESET}"
  echo -e "    ${GREEN}nmcli device disconnect [interface]${RESET}"
  echo -e "    ${GREEN}nmcli device wifi connect \"[SSID]\" password \"[senha]\"${RESET}"
  echo
  echo -e "${CYAN}═════════════════════════════════════════════════════════${RESET}"
  echo -e "${BOLD}${YELLOW}   Por que automatizar?${RESET}"
  echo -e "   Todos esses comandos podem ser executados manualmente, um por um."
  echo -e "   Mas a automação por script traz:"
  echo -e "     ${GREEN}•${RESET} Velocidade: várias etapas em segundos, sem digitação repetitiva."
  echo -e "     ${GREEN}•${RESET} Padronização: sempre a mesma sequência, sem esquecer flags."
  echo -e "     ${GREEN}•${RESET} Tratamento de erros: valida dependências, extrai XML, testa portas."
  echo -e "     ${GREEN}•${RESET} Didática: você entende o que acontece, mas não perde tempo."
  echo -e "   ${BOLD}Entender o manual é essencial — automatizar é a evolução natural.${RESET}"
  echo -e "${CYAN}═════════════════════════════════════════════════════════${RESET}"
  echo
  read -p "$(echo -e "${CYAN}[?]${RESET} Pressione Enter para iniciar a ferramenta...")"
}

# ==========================================
# Salvar estado da rede original
# ==========================================
save_original_network_state() {
  ORIGINAL_WIFI_SSID=$(nmcli -t -f ACTIVE,SSID dev wifi 2>/dev/null | awk -F: '$1=="yes" {print $2; exit}')
  ORIGINAL_WIFI_BSSID=$(nmcli -t -f ACTIVE,BSSID dev wifi 2>/dev/null | awk -F: '$1=="yes" {print $2; exit}' | sed 's/\\//g')
  ORIGINAL_CONNECTED_DEVS=()
  while IFS= read -r line; do
    [ -z "$line" ] && continue
    ORIGINAL_CONNECTED_DEVS+=("$line")
  done <<< "$(nmcli -t -f DEVICE,TYPE,STATE dev 2>/dev/null | awk -F: '$3=="connected" {print $1":"$2}')"
}

# ==========================================
# Desconectar TODAS as interfaces ativas
# ==========================================
disconnect_active_interfaces() {
  echo -e "${CYAN}[*]${RESET} Desconectando TODAS as interfaces ativas (incluindo eth0)..."

  local devs
  devs=$(nmcli -t -f DEVICE,TYPE,STATE dev 2>/dev/null | awk -F: '$3=="connected" {print $1":"$2}')

  while IFS= read -r dev_info; do
    [ -z "$dev_info" ] && continue
    local dev="${dev_info%%:*}"
    local type="${dev_info##*:}"
    echo -e "    ${YELLOW}[!]${RESET} Desconectando $dev ($type)..."
    sudo nmcli device disconnect "$dev" 2>/dev/null
  done <<< "$devs"

  for iface in $(ip -o link show up 2>/dev/null | awk -F': ' '{print $2}' | grep -v '^lo$'); do
    if [[ "$iface" != wlan* ]]; then
      sudo ip link set "$iface" down 2>/dev/null
    fi
  done

  sleep 2
  echo -e "${GREEN}[+]${RESET} Interfaces desconectadas."
}

# ==========================================
# Reconectar à rede original (eth0 + Wi-Fi original)
# ==========================================
reconnect_original_network() {
  echo -e "${CYAN}[*]${RESET} Reconectando interfaces originais..."

  local current_wifi
  current_wifi=$(nmcli -t -f DEVICE,TYPE,STATE dev 2>/dev/null | awk -F: '$2=="wifi" && $3=="connected" {print $1; exit}')
  if [ -n "$current_wifi" ]; then
    sudo nmcli device disconnect "$current_wifi" 2>/dev/null
  fi

  for dev_info in "${ORIGINAL_CONNECTED_DEVS[@]}"; do
    local dev="${dev_info%%:*}"
    local type="${dev_info##*:}"
    if [ "$type" = "ethernet" ]; then
      echo -e "    ${CYAN}[*]${RESET} Reativando $dev..."
      sudo ip link set "$dev" up 2>/dev/null
      sudo nmcli device connect "$dev" 2>/dev/null
    fi
  done

  if [ -n "$ORIGINAL_WIFI_SSID" ]; then
    echo -e "${CYAN}[*]${RESET} Reconectando à rede Wi-Fi original: ${BOLD}$ORIGINAL_WIFI_SSID${RESET}..."
    local password
    password=$(find_saved_password "$ORIGINAL_WIFI_SSID")
    if [ $? -ne 0 ]; then
      read -s -p "$(echo -e "${CYAN}[?]${RESET} Senha para '$ORIGINAL_WIFI_SSID': ")" password
      echo
    fi
    sudo nmcli device wifi connect "$ORIGINAL_WIFI_SSID" password "$password" 2>/dev/null \
      || sudo nmcli device wifi connect "$ORIGINAL_WIFI_BSSID" password "$password" 2>/dev/null
  fi

  sleep 2
  echo -e "${GREEN}[+]${RESET} Rede original restaurada."
  return 0
}

# ==========================================
# Descobrir redes privadas alcançáveis
# ==========================================
detect_reachable_networks() {
  REACHABLE_NETWORKS=()

  local local_cidr
  local_cidr=$(ip route | awk '/scope link/ {print $1; exit}')
  if [ -n "$local_cidr" ]; then
    REACHABLE_NETWORKS+=("$local_cidr")
  fi

  local trace_hops
  trace_hops=$(traceroute -m 5 -n -w 1 8.8.8.8 2>/dev/null | awk 'NR>1 {print $2}' | grep -E '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$')

  while IFS= read -r hop_ip; do
    [ -z "$hop_ip" ] && continue

    if [[ "$hop_ip" =~ ^10\. ]] || [[ "$hop_ip" =~ ^192\.168\. ]] || [[ "$hop_ip" =~ ^172\.(1[6-9]|2[0-9]|3[01])\. ]]; then
      local hop_prefix24
      hop_prefix24=$(echo "$hop_ip" | awk -F. '{print $1"."$2"."$3}')

      local already=0
      for n in "${REACHABLE_NETWORKS[@]}"; do
        local net_prefix24
        net_prefix24=$(echo "$n" | cut -d/ -f1 | awk -F. '{print $1"."$2"."$3}')
        if [ "$net_prefix24" = "$hop_prefix24" ]; then
          already=1
          break
        fi
      done

      if [ "$already" -eq 0 ]; then
        REACHABLE_NETWORKS+=("${hop_prefix24}.0/24")
      fi
    fi
  done <<< "$trace_hops"

  return 0
}

# ==========================================
# Escanear todas as redes alcançáveis na porta 554
# ==========================================
scan_all_networks() {
  DEVICE_IPS=()
  DEVICE_MACS=()
  DEVICE_NETWORKS=()
  SCANNED_NETWORKS=()

  local found_any=0
  local local_cidr
  local_cidr=$(ip route | awk '/scope link/ {print $1; exit}')

  for network in "${REACHABLE_NETWORKS[@]}"; do
    SCANNED_NETWORKS+=("$network")
    echo -e "${CYAN}[*]${RESET} Escaneando rede ${BOLD}$network${RESET} na porta 554..."

    local xml_file
    xml_file=$(mktemp)

    if [ "$network" = "$local_cidr" ]; then
      nmap -p 554 --open -T4 --max-retries 2 -Pn -oX "$xml_file" "$network" > /dev/null 2>&1
    else
      local active_hosts
      active_hosts=$(nmap -sn -T3 "$network" 2>/dev/null | awk '/Nmap scan report for/ {print $NF}' | grep -E '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$')
      if [ -n "$active_hosts" ]; then
        nmap -p 554 --open -T3 --max-retries 3 --host-timeout 30s -Pn -oX "$xml_file" $active_hosts > /dev/null 2>&1
      else
        nmap -p 554 --open -T3 --max-retries 3 --host-timeout 30s -Pn -oX "$xml_file" "$network" > /dev/null 2>&1
      fi
    fi

    local ips
    ips=$(xmlstarlet sel -t -v "//host[ports/port/state[@state='open']]/address[@addrtype='ipv4']/@addr" "$xml_file" 2>/dev/null)

    if [ -n "$ips" ]; then
      while IFS= read -r ip; do
        local mac
        mac=$(xmlstarlet sel -t -v "//host[address[@addr='$ip']]/address[@addrtype='mac']/@addr" "$xml_file" 2>/dev/null)
        [ -z "$mac" ] && mac="N/A"
        DEVICE_IPS+=("$ip")
        DEVICE_MACS+=("$mac")
        DEVICE_NETWORKS+=("$network")
        found_any=1
      done <<< "$ips"
    fi

    rm -f "$xml_file"
  done

  if [ "$found_any" -eq 0 ]; then
    echo -e "${RED}[-]${RESET} Nenhum dispositivo com a porta 554 aberta foi encontrado nas redes escaneadas:"
    for n in "${SCANNED_NETWORKS[@]}"; do
      echo -e "    - ${YELLOW}$n${RESET}"
    done
    return 1
  fi

  echo -e "${GREEN}[+]${RESET} Dispositivos encontrados:"
  local i=1
  for idx in "${!DEVICE_IPS[@]}"; do
    echo -e "    ${BOLD}[$i]${RESET} ${GREEN}${DEVICE_IPS[$idx]}${RESET} - ${YELLOW}${DEVICE_MACS[$idx]}${RESET} - ${GREEN}554 Open${RESET} - ${CYAN}${DEVICE_NETWORKS[$idx]}${RESET}"
    ((i++))
  done
  echo
  return 0
}

# ==========================================
# Obter IP público
# ==========================================
get_public_ip() {
  local ip
  ip=$(curl -s --max-time 5 ifconfig.me)
  if [ -z "$ip" ]; then
    ip=$(curl -s --max-time 5 ipinfo.io/ip)
  fi
  echo "$ip"
}

# ==========================================
# Testar exposição externa de portas
# ==========================================
test_external_exposure() {
  local target_ip="$1"
  local label="$2"
  echo -e "${CYAN}[*]${RESET} Testando exposição externa em ${BOLD}$target_ip${RESET} (${label})..."
  local result
  result=$(nmap -p 554,80,8899 -Pn -T4 --max-retries 2 "$target_ip" 2>/dev/null)
  echo "$result" | grep -E "PORT|554/tcp|80/tcp|8899/tcp"
  echo

  local open_ports
  open_ports=$(echo "$result" | grep -E "^(554|80|8899)/tcp\s+open" | awk '{print $1}')
  if [ -n "$open_ports" ]; then
    echo -e "${RED}[-]${RESET} Portas abertas externamente: ${RED}$open_ports${RESET}"
    echo -e "${RED}[-]${RESET} ATENÇÃO: a câmera pode estar exposta à internet!"
    return 0
  else
    echo -e "${GREEN}[+]${RESET} Nenhuma das portas testadas (554/80/8899) está aberta externamente."
    return 1
  fi
}

# ==========================================
# Listar redes Wi-Fi próximas (ordenadas por sinal)
# ==========================================
list_wifi_networks() {
  echo -e "${CYAN}[*]${RESET} Listando redes Wi-Fi próximas (ordenadas por sinal)..."
  local raw
  raw=$(nmcli -t -f SSID,SIGNAL,SECURITY,BSSID device wifi list 2>/dev/null \
    | awk -F: '$1 != "" && $1 != "--" {print $0}' \
    | sort -t: -k2 -nr \
    | awk -F: '!seen[$1]++' \
    | head -n 10)

  if [ -z "$raw" ]; then
    echo -e "${RED}[-]${RESET} Nenhuma rede Wi-Fi encontrada."
    return 1
  fi

  WIFI_SSIDS=()
  WIFI_BSSIDS=()
  local i=1
  while IFS= read -r line; do
    local ssid signal security bssid
    ssid=$(echo "$line" | cut -d: -f1)
    signal=$(echo "$line" | cut -d: -f2)
    security=$(echo "$line" | cut -d: -f3)
    bssid=$(echo "$line" | cut -d: -f4- | sed 's/\\//g')
    WIFI_SSIDS+=("$ssid")
    WIFI_BSSIDS+=("$bssid")
    echo -e "    ${BOLD}[$i]${RESET} ${GREEN}$ssid${RESET} - Sinal: ${YELLOW}${signal}%${RESET} - Segurança: ${CYAN}$security${RESET} - BSSID: $bssid"
    ((i++))
  done <<< "$raw"
  echo
  return 0
}

# ==========================================
# Buscar senha salva em system-connections
# ==========================================
find_saved_password() {
  local ssid="$1"
  local files
  files=$(sudo find /etc/NetworkManager/system-connections/ -type f 2>/dev/null)
  if [ -z "$files" ]; then
    return 1
  fi
  for f in $files; do
    if grep -q "^ssid=$ssid$" "$f" 2>/dev/null; then
      local psk
      psk=$(sudo grep -E "^psk=" "$f" | head -n1 | cut -d= -f2-)
      if [ -n "$psk" ]; then
        echo "$psk"
        return 0
      fi
    fi
  done
  return 1
}

# ==========================================
# Conectar a uma rede Wi-Fi
# ==========================================
connect_wifi() {
  local ssid="$1"
  local bssid="$2"

  local password
  password=$(find_saved_password "$ssid")
  if [ $? -eq 0 ]; then
    echo -e "${GREEN}[+]${RESET} Senha encontrada no sistema para '$ssid'."
  else
    read -s -p "$(echo -e "${CYAN}[?]${RESET} Senha para '$ssid': ")" password
    echo
  fi

  echo -e "${CYAN}[*]${RESET} Conectando a '$ssid'..."
  local connect_output
  connect_output=$(sudo nmcli device wifi connect "$ssid" password "$password" 2>&1)
  if [ $? -ne 0 ]; then
    connect_output=$(sudo nmcli device wifi connect "$bssid" password "$password" 2>&1)
    if [ $? -ne 0 ]; then
      echo "$connect_output" | sed 's/^/    /'
      echo -e "${RED}[-]${RESET} Falha ao conectar via nmcli."
      return 1
    fi
  fi

  echo -e "${GREEN}[+]${RESET} Conectado a '$ssid' com sucesso."
  return 0
}

# ==========================================
# Função principal
# ==========================================
main() {
  # Salva estado da rede original uma vez, antes do loop
  save_original_network_state

  while true; do
    clear
    print_banner
    check_dependencies

    # Oferta de visualizar os comandos manuais
    clear
    print_banner
    echo -e "${YELLOW}[!]${RESET} Esta ferramenta automatiza vários comandos do Nmap, ffmpeg e rede."
    read -p "$(echo -e "${CYAN}[?]${RESET} Deseja ver a lista de comandos que a ferramenta executa por baixo dos panos? [S/n]: ")" SHOW_CMDS
    case "$SHOW_CMDS" in
      [Ss]*|"")
        show_manual_commands
        ;;
      [Nn]*)
        echo -e "${YELLOW}[!]${RESET} Prosseguindo sem exibir a lista de comandos..."
        sleep 1
        ;;
      *)
        echo -e "${YELLOW}[!]${RESET} Opção inválida. Prosseguindo..."
        sleep 1
        ;;
    esac

    # Passo 1: Detectar redes alcançáveis
    clear
    print_banner
    echo -e "${CYAN}[*]${RESET} Detectando redes internas alcançáveis..."
    detect_reachable_networks
    if [ ${#REACHABLE_NETWORKS[@]} -eq 0 ]; then
      echo -e "${RED}[-]${RESET} Nenhuma rede interna detectada. Abortando..."
      exit 1
    fi
    echo -e "${GREEN}[+]${RESET} Redes alcançáveis detectadas:"
    for n in "${REACHABLE_NETWORKS[@]}"; do
      echo -e "    - ${BOLD}$n${RESET}"
    done
    echo
    read -p "$(echo -e "${CYAN}[?]${RESET} Pressione Enter para iniciar a varredura...")"

    # Passo 2: Escanear todas as redes na porta 554
    clear
    print_banner
    if ! scan_all_networks; then
      echo -e "${RED}[-]${RESET} Abortando..."
      exit 1
    fi
    echo

    # Passo 3: Usuário escolhe o dispositivo
    read -p "$(echo -e "${CYAN}[?]${RESET} Escolha o número do dispositivo [1-${#DEVICE_IPS[@]}]: ")" DEVICE_INDEX
    if ! [[ "$DEVICE_INDEX" =~ ^[0-9]+$ ]] || [ "$DEVICE_INDEX" -lt 1 ] || [ "$DEVICE_INDEX" -gt ${#DEVICE_IPS[@]} ]; then
      echo -e "${RED}[-]${RESET} Opção inválida. Abortando..."
      exit 1
    fi
    TARGET_IP="${DEVICE_IPS[$((DEVICE_INDEX-1))]}"
    echo -e "${GREEN}[+]${RESET} Alvo selecionado: ${BOLD}$TARGET_IP${RESET}"
    echo

    # Passo 4: Executar script Nmap para descobrir URLs RTSP
    clear
    print_banner
    echo -e "${CYAN}[*]${RESET} Executando varredura para descobrir URLs RTSP (isso pode levar um momento)..."
    XML_FILE=$(mktemp)
    nmap -p 554 --script rtsp-methods,rtsp-url-brute -oX "$XML_FILE" "$TARGET_IP" > /dev/null 2>&1

    # Passo 5: Extrair URLs "descobertas" (status 200) do XML
    clear
    print_banner
    echo -e "${CYAN}[*]${RESET} Analisando resultados..."
    discovered_urls=$(xmlstarlet sel -t -v "//table[@key='discovered']/elem" "$XML_FILE" 2>/dev/null)
    rm -f "$XML_FILE"

    if [ -z "$discovered_urls" ]; then
      echo -e "${RED}[-]${RESET} Nenhuma URL RTSP funcional foi descoberta (todas requerem autenticação)."
      echo -e "${RED}[-]${RESET} A varredura encontrou apenas URLs que retornam '401 Unauthorized'."
      exit 2
    fi

    echo -e "${GREEN}[+]${RESET} URLs descobertas (sem necessidade de autenticação):"
    echo "$discovered_urls" | while IFS= read -r url; do
      echo -e "    ${GREEN}$url${RESET}"
    done
    echo
    read -p "$(echo -e "${CYAN}[?]${RESET} Pressione Enter para continuar...")"

    # Passo 6: Perguntar modo de exibição
    clear
    print_banner
    echo -e "${CYAN}[?]${RESET} Como deseja testar os streams?"
    echo -e "    ${BOLD}1)${RESET} Com áudio (abre janela de vídeo + áudio)"
    echo -e "    ${BOLD}2)${RESET} Sem áudio (abre janela de vídeo, som mudo)"
    echo -e "    ${BOLD}3)${RESET} Headless (sem janela, sem áudio - apenas teste rápido)"
    read -p "$(echo -e "${CYAN}[?]${RESET} Escolha uma opção [1-3]: ")" AUDIO_OPTION

    case "$AUDIO_OPTION" in
      1)
        FFPLAY_ARGS="-rtsp_transport tcp -autoexit"
        MODE_DESC="com áudio e vídeo"
        ;;
      2)
        FFPLAY_ARGS="-rtsp_transport tcp -an -autoexit"
        MODE_DESC="sem áudio (vídeo apenas)"
        ;;
      3)
        FFPLAY_ARGS="-rtsp_transport tcp -an -nodisp -autoexit"
        MODE_DESC="headless (sem janela e sem áudio)"
        ;;
      *)
        echo -e "${YELLOW}[!]${RESET} Opção inválida. Usando modo padrão (sem áudio)."
        FFPLAY_ARGS="-rtsp_transport tcp -an -autoexit"
        MODE_DESC="sem áudio (vídeo apenas)"
        ;;
    esac
    echo

    # Passo 7: Perguntar tempo de visualização
    clear
    print_banner
    echo -e "${CYAN}[?]${RESET} Por quanto tempo deseja visualizar cada stream?"
    echo -e "    ${BOLD}1)${RESET} 30 segundos"
    echo -e "    ${BOLD}2)${RESET} 60 segundos"
    echo -e "    ${BOLD}3)${RESET} 300 segundos (5 minutos)"
    echo -e "    ${BOLD}4)${RESET} Sem limite (Ctrl+C para parar)"
    read -p "$(echo -e "${CYAN}[?]${RESET} Escolha uma opção [1-4]: ")" TIME_OPTION

    case "$TIME_OPTION" in
      1) TIMEOUT=30 ;;
      2) TIMEOUT=60 ;;
      3) TIMEOUT=300 ;;
      4) TIMEOUT=0 ;;
      *)
        echo -e "${YELLOW}[!]${RESET} Opção inválida. Usando 30 segundos."
        TIMEOUT=30
        ;;
    esac

    # Passo 8: Validar e reproduzir cada stream
    clear
    print_banner
    echo -e "${CYAN}[*]${RESET} Modo: ${BOLD}$MODE_DESC${RESET}"
    if [ "$TIMEOUT" -eq 0 ]; then
      echo -e "${CYAN}[*]${RESET} Tempo: ${BOLD}sem limite (Ctrl+C para parar)${RESET}"
    else
      echo -e "${CYAN}[*]${RESET} Tempo: ${BOLD}${TIMEOUT}s por stream${RESET}"
    fi
    echo

    echo "$discovered_urls" | while IFS= read -r url; do
      echo -e "${CYAN}[*]${RESET} Testando: ${BOLD}$url${RESET}"

      if ! ffprobe -rtsp_transport tcp -v quiet -print_format json -show_streams "$url" > /dev/null 2>&1; then
        echo -e "${RED}[-]${RESET} ffprobe não conseguiu validar o stream. Pulando..."
        echo
        continue
      fi
      echo -e "${GREEN}[+]${RESET} Stream validado pelo ffprobe. Iniciando reprodução..."

      if [ "$TIMEOUT" -eq 0 ]; then
        echo -e "${YELLOW}[!]${RESET} Sem limite. Pressione Ctrl+C para parar."
        ffplay $FFPLAY_ARGS -loglevel warning "$url"
        result=$?
      else
        echo -e "${YELLOW}[!]${RESET} Reproduzindo por ${TIMEOUT}s..."
        timeout "$TIMEOUT" ffplay $FFPLAY_ARGS -loglevel warning "$url"
        result=$?
      fi

      if [ $result -eq 0 ] || [ $result -eq 124 ]; then
        echo -e "${GREEN}[+]${RESET} Stream ativo e acessível: $url"
      else
        echo -e "${RED}[-]${RESET} Falha ao reproduzir ou stream inacessível: $url"
      fi
      echo
    done

    # ==========================================
    # Passo 9: Verificar exposição externa
    # ==========================================
    clear
    print_banner
    echo -e "${YELLOW}[!]${RESET} Verificação de exposição externa (fora da rede local)"
    echo
    read -p "$(echo -e "${CYAN}[?]${RESET} Você deseja verificar se a Câmera está exposta fora da rede? (Recomendado) [S/n]: ")" EXPOSE_CHECK
    case "$EXPOSE_CHECK" in
      [Ss]*|"")
        ORIGINAL_PUBLIC_IP=$(get_public_ip)
        if [ -z "$ORIGINAL_PUBLIC_IP" ]; then
          echo -e "${RED}[-]${RESET} Não foi possível obter o IP público. Pulando verificação."
        else
          clear
          print_banner
          echo -e "${GREEN}[+]${RESET} IP público da rede original: ${BOLD}$ORIGINAL_PUBLIC_IP${RESET}"
          echo
          echo -e "${CYAN}[*]${RESET} Testando a partir da rede original (pode ser afetado por NAT loopback)..."
          test_external_exposure "$ORIGINAL_PUBLIC_IP" "rede original"
          echo
          echo -e "${YELLOW}[!]${RESET} Por que confirmar em outra rede?"
          echo -e "    Quando você testa o próprio IP público estando dentro da rede original,"
          echo -e "    o roteador pode responder de forma diferente (NAT loopback / hairpinning),"
          echo -e "    fazendo o resultado parecer ${RED}filtered${RESET} mesmo que a porta esteja exposta,"
          echo -e "    ou o contrário. Para ter certeza real, o teste precisa ser feito"
          echo -e "    ${BOLD}no mesmo IP público original${RESET}, mas a partir de ${BOLD}outra rede${RESET} (ex.: 4G/5G)."
          echo -e "    Assim o pacote chega de fora de verdade, sem interferência do seu roteador."
          echo
          read -p "$(echo -e "${CYAN}[?]${RESET} Deseja confirmar o teste no mesmo IP público ($ORIGINAL_PUBLIC_IP) a partir de outra rede? (Recomendado) [S/n]: ")" CONFIRM_OTHER
          case "$CONFIRM_OTHER" in
            [Ss]*|"")
              clear
              print_banner
              echo -e "${YELLOW}[!]${RESET} Siga as instruções abaixo:"
              echo -e "    1) Escolha outra rede Wi-Fi autorizada ou a sua."
              echo -e "    2) Se não tiver outra rede Wi-Fi disponível -> Desligue o Wi-Fi do seu celular."
              echo -e "    3) Ative os dados móveis (4G/5G) e o roteador do celular."
              echo -e "    4) Volte para este terminal e escolha a rede do celular na lista abaixo."
              echo
              read -p "$(echo -e "${CYAN}[?]${RESET} Pressione Enter quando o roteador do celular estiver ativo...")"

              clear
              print_banner
              if list_wifi_networks; then
                read -p "$(echo -e "${CYAN}[?]${RESET} Escolha o número da rede [1-${#WIFI_SSIDS[@]}]: ")" WIFI_INDEX
                if ! [[ "$WIFI_INDEX" =~ ^[0-9]+$ ]] || [ "$WIFI_INDEX" -lt 1 ] || [ "$WIFI_INDEX" -gt ${#WIFI_SSIDS[@]} ]; then
                  echo -e "${RED}[-]${RESET} Opção inválida. Pulando confirmação."
                else
                  SELECTED_SSID="${WIFI_SSIDS[$((WIFI_INDEX-1))]}"
                  SELECTED_BSSID="${WIFI_BSSIDS[$((WIFI_INDEX-1))]}"
                  echo -e "${GREEN}[+]${RESET} Rede selecionada: ${BOLD}$SELECTED_SSID${RESET}"

                  disconnect_active_interfaces
                  sleep 1

                  if connect_wifi "$SELECTED_SSID" "$SELECTED_BSSID"; then
                    clear
                    print_banner
                    echo -e "${CYAN}[*]${RESET} Testando novamente o IP público original ($ORIGINAL_PUBLIC_IP) a partir da nova rede..."
                    test_external_exposure "$ORIGINAL_PUBLIC_IP" "outra rede"
                    echo
                    echo -e "${GREEN}[+]${RESET} Teste de confirmação concluído."
                  else
                    echo -e "${RED}[-]${RESET} Não foi possível conectar à rede selecionada."
                  fi
                fi
              fi
              ;;
            [Nn]*)
              echo -e "${YELLOW}[!]${RESET} Confirmação em outra rede pulada."
              ;;
            *)
              echo -e "${YELLOW}[!]${RESET} Opção inválida. Pulando confirmação."
              ;;
          esac
        fi
        ;;
      [Nn]*)
        echo -e "${YELLOW}[!]${RESET} Verificação de exposição externa pulada."
        ;;
      *)
        echo -e "${YELLOW}[!]${RESET} Opção inválida. Pulando verificação."
        ;;
    esac
    echo

    # ==========================================
    # Passo 10: Loop de repetição
    # ==========================================
    echo
    read -p "$(echo -e "${CYAN}[?]${RESET} Deseja fazer outro teste? [S/n]: ")" ANOTHER_TEST
    case "$ANOTHER_TEST" in
      [Ss]*|"")
        clear
        print_banner
        reconnect_original_network
        sleep 2
        continue
        ;;
      [Nn]*)
        echo -e "${GREEN}[+]${RESET} Encerrando a ferramenta. Até a próxima!"
        exit 0
        ;;
      *)
        echo -e "${YELLOW}[!]${RESET} Opção inválida. Encerrando..."
        exit 0
        ;;
    esac
  done
}

main "$@"
