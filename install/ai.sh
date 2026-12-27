install_ollama() {
  # https://ollama.com/
  print_header "Ollama" "Plataforma local para execução de modelos de linguagem"
  print_details "https://ollama.com" \
    "Roda LLMs (Llama, Mistral, Gemma, Phi) localmente sem nuvem" \
    "API REST compatível com OpenAI, pull de modelos do hub" \
    "Uso: ollama pull llama3, ollama run llama3"
  curl -fsSL https://ollama.com/install.sh | sh
  log_success "Ollama instalado"
}

install_opencode() {
  # https://opencode.ai/
  print_header "OpenCode" "Assistente de engenharia de software no terminal"
  print_details "https://opencode.ai" \
    "Agente de codificação que entende seu repositório inteiro" \
    "Edita arquivos, executa comandos, gerencia git e deploys" \
    "Uso: opencode -p 'refatore esta função'"
  curl -fsSL https://opencode.ai/v2/install | bash
  log_success "OpenCode instalado"
}

install_serena() {
  # https://github.com/oraios/serena
  print_header "Serena" "MCP toolkit semântico para agentes de código"
  print_details "https://github.com/oraios/serena" \
    "Toolkit semântico que permite agentes entenderem seu repositório" \
    "Suporte a MCP (Model Context Protocol), init interativo" \
    "Uso: serena init (primeira execução)"
  if ! command -v uv &>/dev/null; then
    log_info "Instalando uv (gerenciador de projetos Python)..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    source "$HOME/.local/bin/env" 2>/dev/null || true
  fi
  log_info "Instalando Serena via uv..."
  uv tool install -p 3.13 serena-agent
  serena init
  log_success "Serena instalado e inicializado"
}

install_antigravity_cli() {
  # https://antigravity.google/download#antigravity-cli
  print_header "Antigravity CLI" "CLI para desenvolvimento agente-first do Google"
  print_details "https://antigravity.google" \
    "Interface de linha de comando para o ecossistema Antigravity" \
    "Gerencia projetos, agentes e deploys diretamente do terminal" \
    "Uso: antigravity init, antigravity deploy"
  curl -fsSL https://antigravity.google/cli/install.sh | bash
  log_success "Antigravity CLI instalado"
}

install_claude_code() {
  # https://code.claude.com/docs/en/quickstart
  print_header "Claude Code" "Assistente de codificação IA da Anthropic"
  print_details "https://code.claude.com" \
    "Agente de codificação que entende contexto completo do projeto" \
    "Edita arquivos, executa comandos, gerencia git" \
    "Uso: claude code -p 'adicione testes'"
  curl -fsSL https://claude.ai/install.sh | bash
  log_success "Claude Code instalado"
}

install_github_copilot_cli() {
  # https://github.com/features/copilot/cli?locale=pt-br
  print_header "GitHub Copilot CLI" "Assistente de linha de comando com IA do GitHub"
  print_details "https://github.com/features/copilot/cli" \
    "Agente de codificação no terminal que entende o repositório" \
    "Edita arquivos, executa comandos e responde prompts diretos" \
    "Uso: copilot (interativo), copilot -p 'explique este código'"
  curl -fsSL https://gh.io/copilot-install | bash
  log_success "GitHub Copilot CLI instalado"
}

install_antigravity2() {
  # https://antigravity.google/download
  print_header "Antigravity 2.0" "Plataforma de desenvolvimento agente-first do Google"
  print_details "https://antigravity.google/download" \
    "Antigravity Hub: interface visual central para seu workspace agente-first" \
    "Integração com ferramentas do Google (Gemini, Cloud, IDEs)" \
    "Uso: Antigravity para gerenciar agentes e fluxos de trabalho"

  log_info "Limpando instalações anteriores de Antigravity..."
  sudo rm -f /usr/local/bin/antigravity || true
  sudo rm -rf /opt/antigravity || true

  pushd /tmp > /dev/null || return 1
  local url
  url=$(curl -s https://antigravity.google/download | grep -oP 'https://storage\.googleapis\.com/antigravity-public/antigravity-hub/[^"]*/linux-x64/Antigravity\.tar\.gz' | head -1)
  if [ -z "$url" ]; then
    log_error "Não foi possível obter URL do Antigravity 2.0"
    popd > /dev/null
    return 1
  fi

  log_info "Baixando Antigravity 2.0..."
  if ! wget -q -O antigravity.tar.gz "$url"; then
    log_error "Falha ao baixar o Antigravity 2.0"
    popd > /dev/null
    return 1
  fi

  log_info "Extraindo Antigravity 2.0..."
  local extract_dir
  extract_dir="antigravity_extract_$$"
  mkdir -p "$extract_dir"
  if ! tar -xzf antigravity.tar.gz -C "$extract_dir"; then
    log_error "Falha ao extrair o Antigravity 2.0"
    rm -rf "$extract_dir" antigravity.tar.gz
    popd > /dev/null
    return 1
  fi

  local extracted_folder
  extracted_folder=$(find "$extract_dir" -mindepth 1 -maxdepth 1 -type d | head -1)
  if [ -z "$extracted_folder" ]; then
    log_error "Pasta extraída do Antigravity 2.0 não encontrada"
    rm -rf "$extract_dir" antigravity.tar.gz
    popd > /dev/null
    return 1
  fi

  log_info "Instalando Antigravity 2.0 em /opt/antigravity..."
  if ! sudo mv "$extracted_folder" /opt/antigravity; then
    log_error "Falha ao mover Antigravity 2.0 para /opt/antigravity"
    rm -rf "$extract_dir" antigravity.tar.gz
    popd > /dev/null
    return 1
  fi

  rm -rf "$extract_dir" antigravity.tar.gz
  popd > /dev/null || return 1

  log_info "Criando link simbólico para Antigravity..."
  if ! sudo ln -sf /opt/antigravity/antigravity /usr/local/bin/antigravity; then
    log_error "Falha ao criar link simbólico /usr/local/bin/antigravity"
    return 1
  fi

  log_success "Antigravity 2.0 instalado"
}

install_antigravity_ide() {
  # https://antigravity.google/download
  print_header "Antigravity IDE" "IDE para desenvolvimento agente-first"
  print_details "https://antigravity.google/download" \
    "Ambiente de desenvolvimento integrado com suporte nativo a agentes" \
    "Baseado no VS Code com extensões exclusivas Antigravity" \
    "Uso: Antigravity IDE para codificar com assistência de IA integrada"

  log_info "Limpando instalações anteriores do Antigravity IDE..."
  sudo rm -f /usr/local/bin/antigravity-ide || true
  sudo rm -rf /opt/antigravity-ide || true

  pushd /tmp > /dev/null || return 1
  local url
  url=$(curl -s https://antigravity.google/download | grep -oP 'https://edgedl\.me\.gvt1\.com/edgedl/release2/[^"]*/linux-x64/Antigravity%20IDE\.tar\.gz' | head -1)
  if [ -z "$url" ]; then
    log_error "Não foi possível obter URL do Antigravity IDE"
    popd > /dev/null
    return 1
  fi

  log_info "Baixando Antigravity IDE..."
  if ! wget -q -O antigravity-ide.tar.gz "$url"; then
    log_error "Falha ao baixar o Antigravity IDE"
    popd > /dev/null
    return 1
  fi

  log_info "Extraindo Antigravity IDE..."
  local extract_dir
  extract_dir="antigravity_ide_extract_$$"
  mkdir -p "$extract_dir"
  if ! tar -xzf antigravity-ide.tar.gz -C "$extract_dir"; then
    log_error "Falha ao extrair o Antigravity IDE"
    rm -rf "$extract_dir" antigravity-ide.tar.gz
    popd > /dev/null
    return 1
  fi

  local extracted_folder
  extracted_folder=$(find "$extract_dir" -mindepth 1 -maxdepth 1 -type d | head -1)
  if [ -z "$extracted_folder" ]; then
    log_error "Pasta extraída do Antigravity IDE não encontrada"
    rm -rf "$extract_dir" antigravity-ide.tar.gz
    popd > /dev/null
    return 1
  fi

  log_info "Instalando Antigravity IDE em /opt/antigravity-ide..."
  if ! sudo mv "$extracted_folder" /opt/antigravity-ide; then
    log_error "Falha ao mover Antigravity IDE para /opt/antigravity-ide"
    rm -rf "$extract_dir" antigravity-ide.tar.gz
    popd > /dev/null
    return 1
  fi

  rm -rf "$extract_dir" antigravity-ide.tar.gz
  popd > /dev/null || return 1

  log_info "Criando link simbólico para Antigravity IDE..."
  local ide_bin=""
  if [ -f "/opt/antigravity-ide/bin/antigravity-ide" ]; then
    ide_bin="/opt/antigravity-ide/bin/antigravity-ide"
  elif [ -f "/opt/antigravity-ide/antigravity-ide" ]; then
    ide_bin="/opt/antigravity-ide/antigravity-ide"
  else
    ide_bin=$(find /opt/antigravity-ide -type f -name "antigravity-ide" | head -1)
  fi

  if [ -z "$ide_bin" ]; then
    log_error "Executável antigravity-ide não encontrado em /opt/antigravity-ide"
    return 1
  fi

  if ! sudo ln -sf "$ide_bin" /usr/local/bin/antigravity-ide; then
    log_error "Falha ao criar link simbólico /usr/local/bin/antigravity-ide"
    return 1
  fi

  log_success "Antigravity IDE instalado"
}

install_kiro_cli() {
  # https://kiro.dev/cli/
  print_header "Kiro CLI" "CLI de codificação agêntica do Kiro"
  print_details "https://kiro.dev/cli" \
    "CLI de codificação agêntica com IA (binário kiro-cli)" \
    "Instalação oficial via script para Linux, macOS e Windows" \
    "Uso: kiro-cli chat"
  curl -fsSL https://cli.kiro.dev/install | bash
  log_success "Kiro CLI instalado"
}

_run_ai_total=$(catalog_module_total AI)

run_ai() {
  catalog_run_module AI
}
