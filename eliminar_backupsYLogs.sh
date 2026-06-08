#!/bin/bash

# Variables

DIRECTORIO_BACKUPS="$HOME/backup"
DIRECTORIO_LOGS="$HOME/logs"

FECHA_EJECUCION=$(date +"%Y%m%d_%H%M%S")

LOG_DIR="$HOME/logs"
LOG_FILE="$LOG_DIR/depuracion_BkYLog.log"

# Códigos de error

readonly OK=0
readonly ERROR_GENERAL=1
readonly ERROR_PERMISOS=2
readonly PARAMETROS_INVALIDOS=3
readonly CARPETA_NO_EXISTE=4
readonly SIN_ARCHIVOS=5
 

registrar_logs() {
    NIVEL=$1
    MENSAJE=$2

    echo "$(date '+%Y-%m-%d %H:%M:%S') [$NIVEL] $MENSAJE" >> "$LOG_FILE"
}
 

validar_directorio_backups() {

    if [ ! -d "$DIRECTORIO_BACKUPS" ]; then

        registrar_logs ERROR "No existe el directorio de backups"
        exit $CARPETA_NO_EXISTE
    fi
}
 
validar_directorio_logs() {

    if [ ! -d "$DIRECTORIO_LOGS" ]; then

        echo "No existe el directorio de logs"

        exit $CARPETA_NO_EXISTE
    fi
}
 

limpiar_backups_antiguos() {

    mapfile -t BACKUPS < <(
        ls -1tr "$DIRECTORIO_BACKUPS"
    )

    CANTIDAD_BACKUPS=${#BACKUPS[@]}

    if [ "$CANTIDAD_BACKUPS" -eq 0 ]; then

        registrar_logs WARN "No existen backups para eliminar"

        return $SIN_ARCHIVOS
    fi

    for ((i=0; i<2; i++))
    do

        rm -f "$DIRECTORIO_BACKUPS/${BACKUPS[$i]}"

        registrar_logs INFO "Backup eliminado: ${BACKUPS[$i]}"

    done
}

 

limpiar_logs_antiguos() {

    mapfile -t LOGS < <(
        ls -1tr "$DIRECTORIO_LOGS"
    )

    CANTIDAD_LOGS=${#LOGS[@]}

    if [ "$CANTIDAD_LOGS" -eq 0 ]; then

        registrar_logs INFO "No existen logs para depurar"

        return $OK
    fi

    LOGS_A_ELIMINAR=$((CANTIDAD_LOGS - 3))

    for ((i=0; i<LOGS_A_ELIMINAR; i++))
    do

        rm -f "$DIRECTORIO_LOGS/${LOGS[$i]}"
    done

    registrar_logs INFO "Limpieza de logs realizada correctamente"
}


# Main
registrar_logs INFO "Inicio del proceso de limpieza"

validar_directorio_backups

limpiar_backups_antiguos

validar_directorio_logs

limpiar_logs_antiguos

registrar_logs INFO "Proceso finalizado correctamente"
 
