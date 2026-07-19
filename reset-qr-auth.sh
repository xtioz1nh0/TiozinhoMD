#!/bin/bash

# Script para reset da autenticação do Tiozinho Bot
# Autor: Tiozinho
# Versão: Ofc

echo "👾 Tiozinho Bot - Reset da Autenticação"
echo "========================================"
echo ""

if [ ! -d "assets" ]; then
    echo "❌ Erro: Você deve executar este script na pasta raiz do Tiozinho Bot"
    echo "   Fique na pasta onde estão as pastas 'assets' e 'src'"
    exit 1
fi

if [ ! -d "assets/auth/baileys" ]; then
    echo "⚠️  A pasta de autenticação não existe ou já foi apagada"
    echo "   Caminho: ./assets/auth/baileys"
    exit 0
fi

echo "⚠️  ATENÇÃO: Isso apaga TODOS os dados de conexão do bot!"
echo "   Depois de rodar:"
echo "   1. Acesse 'Aparelhos conectados' no WhatsApp e remova o aparelho antigo"
echo "   2. Ligue o bot novamente com 'npm start'"
echo "   3. Informe o número do bot e faça o pareamento de novo"
echo ""
read -p "Quer continuar? (s/N): " confirm

case $confirm in
    [sS]|[sS][iI][mM])
        echo ""
        echo "🔄 Apagando arquivos..."
        
        rm -rf ./assets/auth/baileys
        
        if [ $? -eq 0 ]; then
            echo "✅ Autenticação resetada com sucesso!"
            echo ""
            echo "📝 O que fazer agora:"
            echo "   • Digite: npm start"
            echo "   • Coloque o número: +5567991235631"
            echo "   • Use o código no WhatsApp"
        else
            echo "❌ Erro ao apagar os arquivos"
            exit 1
        fi
        ;;
    *)
        echo "❌ Ação cancelada"
        exit 0
        ;;
esac

echo ""
echo "🚀 Script finalizado!"
