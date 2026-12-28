install_flameshot() {
  # https://flameshot.org/
  print_header "Flameshot" "Ferramenta de captura de tela com anotações"
  print_details "https://flameshot.org" \
    "Captura de tela com editor embutido: setas, caixas, blur, texto" \
    "Upload para imgur, clipboard automático, atalhos globais" \
    "Uso: flameshot gui (captura interativa)"
  sudo apt install flameshot -y
  log_success "Flameshot instalado"
}

install_espanso() {
  # https://espanso.org/docs/install/linux/
  print_header "Espanso" "Expansor de texto para produtividade"
  print_details "https://espanso.org" \
    "Substitui atalhos por texto completo: :email → user@gmail.com" \
    "Match triggers, scripts embutidos, pacotes pré-definidos da comunidade" \
    "Uso: digitar :trigger expande automaticamente"
  local variant="x11"
  if [ "${XDG_SESSION_TYPE:-}" = "wayland" ] || { [ -z "${XDG_SESSION_TYPE:-}" ] && [ -n "${WAYLAND_DISPLAY:-}" ]; }; then
    variant="wayland"
  fi
  local url="https://github.com/espanso/espanso/releases/latest/download/espanso-debian-${variant}-amd64.deb"
  pushd /tmp > /dev/null || return 1
  if ! wget -q -O espanso.deb "$url"; then
    log_error "Falha ao baixar Espanso"
    popd > /dev/null || return 1
    return 1
  fi
  if ! install_deb ./espanso.deb; then
    log_error "Falha ao instalar Espanso"
    rm -f espanso.deb
    popd > /dev/null || return 1
    return 1
  fi
  rm -f espanso.deb
  popd > /dev/null || return 1
  if [ "$variant" = "wayland" ]; then
    sudo setcap "cap_dac_override+p" "$(command -v espanso)"
  fi
  espanso service register
  espanso start
  log_success "Espanso instalado"
}

install_hyperkeys() {
  # https://github.com/xurei/hyperkeys/releases
  print_header "HyperKeys" "Atalhos de teclado personalizados"
  print_details "https://hyperkeys.xureilab.com" \
    "Cria atalhos customizados para abrir apps, scripts e URLs" \
    "Interface visual para configurar combinações de teclas" \
    "Uso: configurar pelo AppImage em ~/Progs"
  sudo apt install libfuse2 -y
  local tag url
  tag=$(curl -s https://api.github.com/repos/xurei/hyperkeys/releases/latest | grep '"tag_name":' | cut -d'"' -f4)
  if [ -z "$tag" ]; then
    log_error "Não foi possível obter a versão mais recente do HyperKeys"
    return 1
  fi
  url="https://github.com/xurei/hyperkeys/releases/download/${tag}/HyperKeys-${tag#v}.AppImage"
  pushd /tmp > /dev/null || return 1
  wget -q -O HyperKeys.AppImage "$url"
  chmod 755 HyperKeys.AppImage
  mkdir -p "$HOME/Progs"
  cp HyperKeys.AppImage "$HOME/Progs"
  popd > /dev/null || return 1
  log_success "HyperKeys ${tag#v} instalado em ~/Progs"
}

install_imwheel() {
  # https://imwheel.sourceforge.net/
  print_header "IMWheel" "Ajuste de velocidade do scroll do mouse"
  print_details "https://imwheel.sourceforge.net" \
    "Acelera o scroll do mouse em aplicações (navegador, terminal)" \
    "Configura por ~/.imwheelrc com sensibilidade personalizada" \
    "Uso: imwheel (iniciar), imwheel -k (matar)"
  sudo apt-get install -y imwheel libxcb-cursor0
  cat > "$HOME/.imwheelrc" << EOF
.*
None,      Up,   Button4, 3
None,      Down, Button5, 3
Control_L, Up,   Control_L|Button4
Control_L, Down, Control_L|Button5
Shift_L,   Up,   Shift_L|Button4
Shift_L,   Down, Shift_L|Button5
EOF
  imwheel
  log_success "IMWheel configurado"
}

install_gparted() {
  # https://gparted.org/
  print_header "GParted" "Gerenciador de partições de disco"
  print_details "https://gparted.org" \
    "Redimensiona, move, cria e deleta partições (ext4, ntfs, fat)" \
    "Interface gráfica com preview das operações antes de aplicar" \
    "Uso: sudo gparted"
  sudo apt-get install -y gparted
  log_success "GParted instalado"
}

install_waveterm() {
  # https://www.waveterm.dev/download
  print_header "Wave Terminal" "Terminal moderno com widgets integrados"
  print_details "https://www.waveterm.dev" \
    "Terminal com blocos de saída, preview de imagens/links/HTML" \
    "Suporte a sessões, abas, busca visual e histórico rico" \
    "Uso: wave"
  local url
  url=$(curl -s https://www.waveterm.dev/download | grep -o 'https://dl.waveterm.dev/releases-w2/waveterm-linux-amd64-[0-9.]\+\.deb' | head -1)
  if [ -z "$url" ]; then
    log_error "Não foi possível obter URL do Wave Terminal"
    return 1
  fi
  pushd /tmp > /dev/null || return 1
  wget -q -O waveterm.deb "$url"
  install_deb ./waveterm.deb
  rm -f waveterm.deb
  popd > /dev/null || return 1
  log_success "Wave Terminal instalado"
}

install_warpreminal() {
  # https://www.warp.dev/download
  print_header "Warp Terminal" "Terminal moderno com IA integrada"
  print_details "https://www.warp.dev" \
    "Terminal com IA para explicar erros e sugerir comandos" \
    "Blocos de comando, histórico pesquisável, worktrees" \
    "Uso: warp"

  if command -v warp &>/dev/null; then
    log_info "Warp Terminal já instalado: $(warp --version 2>&1 | head -1)"
    return 0
  fi

  pushd /tmp > /dev/null || return 1
  local page_url="https://app.warp.dev/get_warp?package=deb"
  local url
  url=$(curl -sI "$page_url" | grep -i "location:" | awk '{print $2}' | tr -d '\r')
  if [ -z "$url" ]; then
    url="$page_url"
  fi

  log_info "↪ Baixando: $url"
  wget -q -O warp.deb "$url" || { log_error "Falha ao baixar Warp Terminal"; popd > /dev/null || true; return 1; }
  install_deb ./warp.deb || { log_error "Falha ao instalar Warp Terminal"; popd > /dev/null || true; return 1; }
  rm -f warp.deb
  popd > /dev/null || return 1
  log_success "Warp Terminal instalado"
}

install_drawio() {
  # https://github.com/jgraph/drawio-desktop/releases
  print_header "Draw.io" "Editor de diagramas e fluxogramas"
  print_details "https://www.drawio.com" \
    "Cria diagramas UML, fluxogramas, mapas mentais, wireframes" \
    "Exporta para PNG, SVG, PDF; integra com Google Drive e Git" \
    "Uso: drawio"
  local tag url
  tag=$(curl -s https://api.github.com/repos/jgraph/drawio-desktop/releases/latest | grep '"tag_name":' | cut -d'"' -f4)
  [ -z "$tag" ] && log_error "Não foi possível obter versão do Draw.io" && return 1
  url="https://github.com/jgraph/drawio-desktop/releases/download/${tag}/drawio-amd64-${tag#v}.deb"
  pushd /tmp > /dev/null || return 1
  wget -q -O drawio.deb "$url"
  install_deb ./drawio.deb
  rm -f drawio.deb
  popd > /dev/null || return 1
  log_success "Draw.io ${tag#v} instalado"
}

install_stacer() {
  # https://github.com/oguzhaninan/Stacer
  print_header "Stacer" "Otimizador e monitor do sistema"
  print_details "https://github.com/oguzhaninan/Stacer" \
    "Limpa cache, desinstala pacotes, gerencia serviços e apps de inicio" \
    "Monitor de CPU/RAM/disco em tempo real" \
    "Uso: stacer (ou Stacer no menu)"
  sudo apt install -y stacer
  log_success "Stacer instalado"
}

install_bleachbit() {
  # https://www.bleachbit.org/
  print_header "BleachBit" "Limpeza de cache e lixo do sistema"
  print_details "https://www.bleachbit.org" \
    "Limpa cache do navegador, APT, logs, lixeira e temporários" \
    "Modo seco (preview) antes de deletar, regras customizáveis" \
    "Uso: bleachbit --clean system.cache system.tmp"
  local osv page url
  osv=$(. /etc/os-release && echo "${VERSION_ID//./}")
  page=$(curl -fsSL https://www.bleachbit.org/download/linux 2>/dev/null || true)
  url=$(printf '%s\n' "$page" | grep -oE 'https://download\.bleachbit\.org/get/bleachbit_[^"]*_all_ubuntu'"$osv"'\.deb' | head -n1)
  if [ -n "$url" ]; then
    log_info "↪ Baixando: $url"
    pushd /tmp > /dev/null || return 1
    if wget -q -O bleachbit.deb "$url" && install_deb ./bleachbit.deb; then
      rm -f bleachbit.deb
      popd > /dev/null || return 1
      log_success "BleachBit instalado"
      return 0
    fi
    rm -f bleachbit.deb
    popd > /dev/null || return 1
    log_error "Falha ao instalar o .deb oficial do BleachBit; usando o repositório Ubuntu"
  else
    log_info "Pacote .deb oficial do BleachBit não encontrado para Ubuntu ${osv}; usando o repositório Ubuntu"
  fi
  if ! sudo apt install -y bleachbit; then
    log_error "Falha ao instalar BleachBit"
    return 1
  fi
  log_success "BleachBit instalado"
}

install_timeshift() {
  # https://github.com/linuxmint/timeshift
  print_header "Timeshift" "Backup incremental do sistema com snapshots"
  print_details "https://github.com/linuxmint/timeshift" \
    "Snapshots do sistema (rsync ou btrfs) para recuperação rápida" \
    "Agendamento automático, restauração via boot menu" \
    "Uso: sudo timeshift --create --comments 'antes da atualização'"
  sudo apt install -y timeshift
  log_success "Timeshift instalado"
}

install_moji() {
  # https://github.com/alexishida/Moji
  print_header "Moji" "Editor de Markdown leve para desktop"
  print_details "https://alexishida.com/moji/" \
    "Abre, lê, edita e exporta arquivos Markdown" \
    "Preview de Markdown com shortcodes de emoji" \
    "Uso: moji arquivo.md"

  if command -v moji &>/dev/null; then
    log_info "Moji já instalado"
    return 0
  fi

  local url
  url=$(curl -fsSL https://api.github.com/repos/alexishida/Moji/releases/latest 2>/dev/null | grep -o 'https://[^"]*amd64\.deb' | head -n1)
  if [ -z "$url" ]; then
    url="https://github.com/alexishida/Moji/releases/download/v1.0.7/Moji-1.0.7-amd64.deb"
  fi

  pushd /tmp > /dev/null || return 1
  wget -q -O moji.deb "$url" || { log_error "Falha ao baixar Moji"; popd > /dev/null || return 1; return 1; }
  install_deb ./moji.deb
  rm -f moji.deb
  popd > /dev/null || return 1
  log_success "Moji instalado"
}

_run_tools_desktop_total=$(catalog_module_total TOOLS_DESKTOP)

run_tools_desktop() {
  catalog_run_module TOOLS_DESKTOP
}
