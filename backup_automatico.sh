#!/bin/bash

#################### APRESENTAÇÃO ##########################

# ARQUIVO: backup_automatico.sh
# DESCRIÇÃO: shell script para realizar backups automáticos
# AUTOR: di3go

############################################################

##################### MONTAR HD ############################

echo "MONTAR O HD"
echo "Primeiro é necessário montar o hd para enviar os arquivos para backup"

## Declarar Variáveis ##
DISCO=${1:-sdb}
DESTINO='/mnt/hd1'

## Verificar se disco existe ##
if [ ! -b "/dev/$DISCO" ]; then
    echo "Erro: Disco /dev/$DISCO não encontrado!"
    echo "Discos disponíveis:"
    lsblk -d -o NAME,SIZE,TYPE | grep disk
    exit 1
fi

## Verifica se o destino já existe ##
if [ ! -d "$DESTINO" ];
then
	echo "Preparando o destino..."
	sudo mkdir /mnt/hd1
	echo "Destino pronto!"
fi

## Busca a maior partição ##
MAIOR=$(lsblk -b -n -o NAME,SIZE,TYPE /dev/$DISCO 2>/dev/null | grep part | sort -k2 -nr | head -1)

if [ -z "$MAIOR" ]; then
    echo "Nenhuma partição encontrada em /dev/$DISCO"
    exit 1
fi

## Remove caracteres de tree (├─, └─, │) e espaços extras ##
PART=$(echo "$MAIOR" | awk '{print $1}' | sed 's/[├└│─]//g')
TAM=$(echo "$MAIOR" | awk '{print $2}')
TAM_GB=$(echo "$TAM" | awk '{printf "%.2f", $1/1024/1024/1024}')

echo "Maior partição: /dev/$PART"
echo "Tamanho: $TAM_GB GB"

## Verifica se já está montada ##
if mount | grep -q "/dev/$PART"; then
    ONDE=$(mount | grep "/dev/$PART" | awk '{print $3}')
    echo "⚠ATENÇÃO: Desmontaremos o a partição para remonata-la novamente"
    sudo umount "$ONDE"
fi

## Realizar montagem ##
sudo mount -t ntfs-3g -o rw,uid=1000,gid=1000,dmask=002,fmask=113 /dev/$PART $DESTINO

## Verifica se montou corretamente ##
if mount | grep -q "$DESTINO"; 
then
    echo "Montagem realizada com sucesso!"
    echo "Acesse seus arquivos em: $DESTINO"
    ls -la $DESTINO
else
    echo "Falha na montagem!"
fi


###########################################################

################## COPIAR ARQUIVOS ########################

## Declar Variáveis ##
ARQUIVOS=("/usr/local/bin" "/home/$USER/Documentos" "/home/$USER/Imagens")
DATE=$(date "+%d_%m_%Y")
PASTA="backup_automatico_$DATE"
CAMINHO_BACKUP="$DESTINO/.backups/$PASTA"


## CRIAR NOVA PASTA DE BACKUP ##

echo "Criando pasta para backup..."
mkdir -p $CAMINHO_BACKUP

if [ $? -ne 0 ]; then
    echo "Erro ao criar diretório de backup!"
    exit 1
fi

echo "Nova pasta criada: $CAMINHO_BACKUP"


## ITERAR CADA DIRETÓRIO ##
echo ""
echo "Copiando diretórios..."
for d in ${ARQUIVOS[@]};
do 
	# Verificar se o diretório existe
    	if [ ! -d "$d" ]; then
        	echo "Aviso: Diretório $d não encontrado. Pulando..."
        	continue
    	fi	
	cp -r "$d" "$CAMINHO_BACKUP"
	echo "$d teve seu backup feito"
done

## COMPACTANDO BACKUP ##
echo ""
echo "Compactando a pasta..."
tar -cvzf "$DESTINO/.backups/$PASTA.tar.gz" "$CAMINHO_BACKUP" && rm -rf "$CAMINHO_BACKUP"

echo ""
echo "Backup concluido!"
echo "Seus arquivos estão em $DESTINO/.backups"

###########################################################
