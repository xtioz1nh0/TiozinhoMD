#!/bin/bash

# Script de atualização automática do bot
# Autor: Tiozinho
# Versão: Ofc
# Compatível com: VPS, WSL2 e Termux

set -e 

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[1;35m'
CYAN='\033[0;36m'
NC='\033[0m'

detect_environment() {
    if [ -d "/data/data/com.termux" ]; then
        echo "termux"
    elif grep -qi microsoft /proc/version 2>/dev/null; then
        echo "wsl"
    else
        echo "vps"
    fi
}

ENV_TYPE=$(detect_environment)

if [ "$ENV_TYPE" = "termux" ]; then
    TEMP_DIR="$HOME/.cache/tiozinho-bot-update"
    mkdir -p "$TEMP_DIR"
else
    TEMP_DIR="/tmp"
fi

print_color() {
    local color=$1
    local message=$2
    echo -e "${color}${message}${NC}"
}

print_header() {
    echo
    print_color $PURPLE "=================================="
    print_color $PURPLE "$1"
    print_color $PURPLE "=================================="
    echo
}

ask_yes_no() {
    local question=$1
    while true; do
        read -p "$(echo -e "${YELLOW}${question} (s/n): ${NC}")" yn
        case $yn in
            [SsYy]* ) return 0;;
            [NnNn]* ) return 1;;
            * ) echo "Por favor, responda s (sim) ou n (não).";;
        esac
    done
}

check_dependencies() {
    local missing_deps=()
    
    if ! command -v git &> /dev/null; then
        missing_deps+=("git")
    fi
    
    if ! command -v node &> /dev/null && ! command -v nodejs &> /dev/null; then
        missing_deps+=("nodejs")
    fi
    
    if [ ${#missing_deps[@]} -gt 0 ]; then
        print_color $RED "❌ Dependências faltando: ${missing_deps[*]}"
        
        if [ "$ENV_TYPE" = "termux" ]; then
            print_color $YELLOW "💡 Instale com: pkg install ${missing_deps[*]}"
        else
            print_color $YELLOW "💡 Instale as dependências necessárias primeiro."
        fi
        exit 1
    fi
}

check_git_repo() {
    if ! git rev-parse --git-dir > /dev/null 2>&1; then
        print_color $RED "❌ Erro: Este diretório não é um repositório Git!"
        print_color $YELLOW "💡 Dica: Execute este script na pasta raiz do Tiozinho Bot."
        exit 1
    fi
}

check_package_json() {
    if [ ! -f "package.json" ]; then
        print_color $RED "❌ Erro: package.json não encontrado!"
        print_color $YELLOW "💡 Dica: Execute na pasta raiz onde está o package.json."
        exit 1
    fi
}

get_version() {
    local file=$1
    if [ -f "$file" ]; then
        local node_cmd="node"
        if ! command -v node &> /dev/null && command -v nodejs &> /dev/null; then
            node_cmd="nodejs"
        fi
        
        $node_cmd -pe "JSON.parse(require('fs').readFileSync('$file', 'utf8')).version" 2>/dev/null || echo "não encontrada"
    else
        echo "não encontrada"
    fi
}

check_remote() {
    if ! git remote get-url origin > /dev/null 2>&1; then
        print_color $RED "❌ Erro: Remote 'origin' não configurado!"
        print_color $YELLOW "💡 Configure com: git remote add origin <URL_DO_REPOSITORIO>"
        exit 1
    fi
}

create_backup() {
    local backup_dir="backup_$(date +%Y%m%d_%H%M%S)"
    print_color $BLUE "📦 Criando backup das suas alterações em: $backup_dir"
    
    mkdir -p "$backup_dir"
    
    git status --porcelain | while read status file; do
        if [[ "$status" == " M" ]] || [[ "$status" == "M " ]] || [[ "$status" == "MM" ]]; then
            mkdir -p "$backup_dir/$(dirname "$file")" 2>/dev/null || true
            cp "$file" "$backup_dir/$file" 2>/dev/null || true
            print_color $GREEN "  ✅ Backup criado para: $file"
        fi
    done
    
    echo "backup_dir=$backup_dir" > .update_backup_info
    print_color $GREEN "✅ Backup completo!"
}

show_file_differences() {
    print_color $BLUE "🔍 Verificando diferenças..."
    
    git fetch origin
    
    local current_branch=$(git branch --show-current)
    local remote_branch="origin/$current_branch"
    
    if ! git show-ref --verify --quiet refs/remotes/$remote_branch; then
        print_color $YELLOW "⚠️  Branch remota não encontrada. Usando origin/main ou origin/master..."
        if git show-ref --verify --quiet refs/remotes/origin/main; then
            remote_branch="origin/main"
        elif git show-ref --verify --quiet refs/remotes/origin/master; then
            remote_branch="origin/master"
        else
            print_color $RED "❌ Nenhuma branch remota válida!"
            exit 1
        fi
    fi
    
    echo "remote_branch=$remote_branch" >> .update_backup_info
    
    local new_files=$(git diff --name-only HEAD..$remote_branch --diff-filter=A)
    if [ ! -z "$new_files" ]; then
        print_color $GREEN "📁 Arquivos NOVOS:"
        echo "$new_files" | while read file; do
            print_color $GREEN "  + $file"
        done
        echo
    fi
    
    local deleted_files=$(git diff --name-only HEAD..$remote_branch --diff-filter=D)
    if [ ! -z "$deleted_files" ]; then
        print_color $RED "🗑️ Arquivos REMOVIDOS na atualização:"
        echo "$deleted_files" | while read file; do
            print_color $RED "  - $file"
        done
        echo
        if ask_yes_no "⚠️  Deseja deletar esses arquivos também?"; then
            echo "delete_files=yes" >> .update_backup_info
        else
            echo "delete_files=no" >> .update_backup_info
        fi
        echo
    fi
    
    local modified_files=$(git diff --name-only HEAD..$remote_branch --diff-filter=M)
    if [ ! -z "$modified_files" ]; then
        print_color $YELLOW "✏️ Arquivos ATUALIZADOS:"
        echo "$modified_files" | while read file; do
            print_color $YELLOW "  ~ $file"
        done
        echo
    fi
    
    local conflicted_files=""
    if [ ! -z "$modified_files" ]; then
        echo "$modified_files" | while read file; do
            if git diff --quiet HEAD "$file" 2>/dev/null; then
                continue
            else
                echo "$file" >> .potential_conflicts
            fi
        done
        
        if [ -f .potential_conflicts ]; then
            conflicted_files=$(cat .potential_conflicts)
            rm .potential_conflicts
        fi
    fi
    
    if [ ! -z "$conflicted_files" ]; then
        print_color $PURPLE "⚠️  Atenção: Arquivos que tem alteração sua e da atualização:"
        echo "$conflicted_files" | while read file; do
            print_color $PURPLE "  ⚠️  $file"
        done
        print_color $YELLOW "🔧 Vamos tentar mesclar automaticamente."
        echo
    fi
}

apply_updates() {
    source .update_backup_info
    
    print_color $BLUE "🔄 Aplicando atualizações..."
    
    git config pull.rebase false 2>/dev/null || true
    
    local merge_strategy="ort"
    if ! git merge -s ort --help &> /dev/null; then
        merge_strategy="recursive"
        print_color $YELLOW "ℹ️  Usando modo compatível com versão antiga do Git"
    fi
    
    print_color $YELLOW "🔧 Mesclando alterações..."
    
    if git merge -X $merge_strategy $remote_branch --no-commit --no-ff 2>/dev/null; then
        print_color $GREEN "✅ Merge feito com sucesso!"
        
        if [[ "${delete_files:-no}" == "yes" ]]; then
            git diff --name-only HEAD..$remote_branch --diff-filter=D | while read file; do
                if [ -f "$file" ]; then
                    rm "$file"
                    git add "$file"
                    print_color $GREEN "  🗑️ Removido: $file"
                fi
            done
        fi
        
        git commit -m "🤖 Atualização Tiozinho Bot" 2>/dev/null || {
            print_color $YELLOW "ℹ️ Já estava atualizado, nada novo pra salvar"
        }
        
    else
        print_color $RED "❌ Não deu pra mesclar sozinho!"
        
        git merge --abort 2>/dev/null || true
        
        print_color $RED "⚠️  Arquivos com conflito:"
        git diff --name-only HEAD $remote_branch | while read file; do
            print_color $RED "  ⚠️  $file"
        done
        
        echo
        print_color $YELLOW "💡 O que fazer:"
        print_color $YELLOW "  1) Pegar tudo da atualização (sobrescreve suas mudanças)"
        print_color $YELLOW "  2) Manter só suas mudanças (não atualiza)"
        print_color $YELLOW "  3) Cancelar e arrumar na mão"
        echo
        
        read -p "Escolha (1-3): " choice
        
        case $choice in
            1)
                print_color $YELLOW "⚠️  Suas alterações serão perdidas!"
                if ask_yes_no "Tem certeza?"; then
                    git reset --hard $remote_branch
                    print_color $GREEN "✅ Atualização aplicada!"
                else
                    print_color $BLUE "ℹ️ Cancelado."
                    return 1
                fi
                ;;
            2)
                print_color $BLUE "ℹ️ Manterei suas alterações, não atualizei."
                return 1
                ;;
            3)
                print_color $BLUE "ℹ️ Cancelado. Resolva com: git merge $remote_branch"
                return 1
                ;;
            *)
                print_color $RED "❌ Opção inválida!"
                return 1
                ;;
        esac
    fi
}

cleanup() {
    rm -f .update_backup_info .potential_conflicts
}

main() {
    print_header "👾 SCRIPT DE ATUALIZAÇÃO TIOZINHO BOT"
    
    case $ENV_TYPE in
        termux)
            print_color $CYAN "📱 Ambiente: Termux (Android)"
            ;;
        wsl)
            print_color $CYAN "🐧 Ambiente: WSL2 / Windows"
            ;;
        vps)
            print_color $CYAN "🖥️  Ambiente: VPS / Servidor Linux"
            ;;
    esac
    echo
    
    print_color $BLUE "🔍 Verificando dependências..."
    check_dependencies
    
    print_color $BLUE "🔍 Verificando arquivos..."
    check_git_repo
    check_package_json
    check_remote
    
    print_color $PURPLE "📊 VERSÕES:"
    local local_version=$(get_version "package.json")
    
    git fetch origin 2>/dev/null || {
        print_color $RED "❌ Erro ao conectar no repositório!"
        print_color $YELLOW "💡 Cheque a internet."
        exit 1
    }
    
    local current_branch=$(git branch --show-current)
    local remote_branch="origin/$current_branch"
    
    if ! git show-ref --verify --quiet refs/remotes/$remote_branch; then
        if git show-ref --verify --quiet refs/remotes/origin/main; then
            remote_branch="origin/main"
        elif git show-ref --verify --quiet refs/remotes/origin/master; then
            remote_branch="origin/master"
        fi
    fi
    
    local remote_version="não encontrada"
    local remote_package="$TEMP_DIR/remote_package_$$.json"
    if git show $remote_branch:package.json > "$remote_package" 2>/dev/null; then
        remote_version=$(get_version "$remote_package")
        rm -f "$remote_package"
    fi
    
    print_color $([ "$local_version" = "$remote_version" ] && echo $GREEN || echo $RED) "  📦 Sua versão:     $local_version"
    print_color $GREEN "  🌐 Versão remota: $remote_version"
    echo
    
    if ! git diff-index --quiet HEAD --; then
        print_color $YELLOW "⚠️  Você tem mudanças feitas por você!"
        if ask_yes_no "Quer fazer backup antes?"; then
            create_backup
        fi
        echo
    fi
    
    if git diff --quiet HEAD $remote_branch 2>/dev/null; then
        print_color $GREEN "✅ Já está tudo atualizado!"
        cleanup
        exit 0
    fi
    
    show_file_differences
    
    if ask_yes_no "🚀 Aplicar atualizações?"; then
        apply_updates
        
        if [ $? -eq 0 ]; then
            print_color $GREEN "✅ ATUALIZAÇÃO PRONTA!"
            
            local new_version=$(get_version "package.json")
            if [ "$new_version" != "$local_version" ]; then
                print_color $PURPLE "🎉 Versão: $local_version → $new_version"
            fi
            
            print_color $YELLOW "💡 O que fazer agora:"
            print_color $YELLOW "  1. Confira se tudo funciona"
            print_color $YELLOW "  2. Rode: npm install se aparecer aviso"
            print_color $YELLOW "  3. Ligue o bot com: npm start"
            
            if [ -f .update_backup_info ]; then
                source .update_backup_info
                if [ ! -z "${backup_dir:-}" ] && [ -d "$backup_dir" ]; then
                    print_color $BLUE "📦 Backup salvo em: $backup_dir"
                fi
            fi
        else
            print_color $RED "❌ Não foi possível concluir a atualização."
        fi
    else
        print_color $BLUE "ℹ️ Cancelado por você."
    fi
    
    cleanup
    print_color $PURPLE "🏁 SCRIPT FINALIZADO!"
}

trap cleanup EXIT INT TERM

main "$@"
