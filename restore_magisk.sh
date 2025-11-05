#!/bin/bash
# ================================================================
#  MAGISK RESTORE SCRIPT - versión segura con confirmación previa
#  Este script restaura una copia de seguridad de Magisk
#  (hecha con magisk-backup.sh) desde tu PC con Ubuntu.
#
#  IMPORTANTE:
#  - NO ejecutes este script en modo Fastboot ni Recovery.
#  - Ejecuta con el dispositivo encendido, con ADB activo y Magisk funcionando.
# ================================================================

BACKUP_FILE="magisk-backup-latest.tar.gz"   # Cambia el nombre si tu backup tiene otro
REMOTE_TMP_PATH="/data/local/tmp/${BACKUP_FILE}"

echo "=============================================================="
echo "   RESTAURACIÓN DE BACKUP DE MAGISK"
echo "=============================================================="
echo ""
echo "🔹 Asegúrate de haber hecho antes:"
echo "   1️⃣ Habilitar la Depuración USB (Developer Options)."
echo "   2️⃣ En tu PC ejecutar:"
echo "       adb kill-server"
echo "       adb start-server"
echo "       adb devices"
echo "   3️⃣ Confirmar que Magisk está funcionando correctamente."
echo ""
echo "   Dentro de Magisk, verifica que:"
echo "     - En Superuser Access → 'ADB Only'"
echo "     - En Superuser → marca el permiso a [SharedUID] Shell"
echo "     - Mount Namespace Mode → 'Global Namespace'"
echo ""
echo "=============================================================="
echo ""

# Verificar que adb detecta el dispositivo
adb devices | grep -w "device" >/dev/null 2>&1
if [ $? -ne 0 ]; then
  echo "❌ No se detecta ningún dispositivo ADB. Conecta el móvil y activa la depuración USB."
  exit 1
fi

# Verificar conexión root
echo "🔎 Probando acceso root..."
adb shell su -c "id" 2>/dev/null | grep -q "uid=0"
if [ $? -ne 0 ]; then
  echo "❌ No se pudo obtener acceso root. Asegúrate de haber concedido permisos root a ADB en Magisk."
  exit 1
fi

# Verificar que el fichero existe localmente
if [ ! -f "${BACKUP_FILE}" ]; then
  echo "❌ No se encuentra el archivo de backup '${BACKUP_FILE}' en la carpeta actual."
  echo "   Copia tu backup aquí y vuelve a ejecutar este script."
  exit 1
fi

# Subir el backup al dispositivo
echo "📤 Copiando backup al dispositivo..."
adb push "${BACKUP_FILE}" /data/local/tmp/ >/dev/null
if [ $? -ne 0 ]; then
  echo "❌ Error al copiar el backup al dispositivo."
  exit 1
fi

# Verificar si ya existe magisk.db
echo "🔎 Comprobando si existe una instalación actual de Magisk..."
adb shell su -c "ls /data/adb/magisk.db" >/dev/null 2>&1
if [ $? -eq 0 ]; then
  echo ""
  echo "⚠️  Se ha detectado una instalación actual de Magisk (/data/adb/magisk.db)."
  echo "   Restaurar el backup sobrescribirá la configuración y módulos actuales."
  read -p "¿Deseas continuar? (escribe 'SI' para confirmar): " confirm
  if [ "$confirm" != "SI" ]; then
    echo "❎ Restauración cancelada por el usuario."
    adb shell su -c "rm -f ${REMOTE_TMP_PATH}" >/dev/null
    exit 0
  fi
fi

# Realizar restauración
echo ""
echo "📦 Restaurando backup en /data/adb..."
adb shell su -c "tar xzf ${REMOTE_TMP_PATH} -C /data"
if [ $? -ne 0 ]; then
  echo "❌ Error durante la restauración del backup."
  exit 1
fi

# Limpieza
adb shell su -c "rm -f ${REMOTE_TMP_PATH}" >/dev/null

echo ""
echo "✅ Restauración completada correctamente."
echo "🔁 Reinicia el dispositivo para aplicar los cambios:"
echo "    adb reboot"
echo ""
echo "💡 Consejo: Antes de usar Magisk, ejecuta en ADB:"
echo "    adb shell su -c \"ls /data/adb\""
echo "para comprobar que todo está en su sitio."
echo ""
echo "=============================================================="
