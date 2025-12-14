#!/bin/bash

#################### APRESENTAÇÃO ##########################

# ARQUIVO: backup_automatico.sh
# DESCRIÇÃO: shell script para realizar backups automáticos
# AUTOR: di3go

############################################################

##################### FUNÇÃO INPUT #########################

function montarDisco {
	clear

	echo -e "\033[33m=== Lista dos discos disponíveis atualmente === \033[0m"
	echo ""
	
	lsblk


	echo ""
	echo -n "Insira o nome do disco: "
	read disco

	if [[ ! "$disco" =~ ^[a-zA-Z0-9_-]+$ ]]; then
                echo "$disco não é um nome válido!"
                echo -n "Deseja tentar de novo [y/n]: " 
                read resposta
                if [ "${resposta,,}" = "y" ]; then
                        clear
                        montarDisco
                else
			echo -e "\033[36mSaindo... \033[0m"
                        exit 1
                fi
	fi

	if [ ! -b "/dev/$disco" ]; then
		echo ""
		echo -e "\033[31m/dev/$disco não é um dispositivo de bloco válido\033[0m"
		echo -n "Deseja tentar de novo [y/n]: " 
		read resposta
		if [ "${resposta,,}" = "y" ]; then
			clear
			montarDisco
		else
			echo -e "\033[36mSaindo... \033[0m"
			exit 1
		fi
	fi

	if findmnt "/dev/$disco" > /dev/null 2>&1; then
        	echo "AVISO: /dev/$disco já está montado"
	   	echo -e "\033[36mSaindo... \033[0m"
		exit 1
	fi

	echo -e  "\033[36mMontando /dev/$disco... \033[0m"
        echo ""
	
	if udisksctl mount -b "/dev/$disco"; then
		echo ""
        	echo -e "\033[32mSUCESSO: Disco montado! \033[0m"
		exit 1
	else
		echo -e "\033[31mErro ao montar\033[0m"
		exit 1
	fi
}

##################### CÓDIGO ###########################

montarDisco

