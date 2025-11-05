#!/bin/bash
#
# 🧱 restore_magisk.sh
# --------------------
# Restaura un backup de Magisk creado previamente con backup_magisk.sh.
#
# ⚠️ IMPORTANTE:
# - No ejecutar este script en modo FASTBOOT ni RECOVERY.
# - El dispositivo debe estar encendido, con Android cargado y Magisk funcional.
#
# Este script realiza:
#   1. Verificación de conexión ADB.
#   2. Verificación de acceso root con Magisk.
#   3. Carga del archivo .tgz al dispositivo.
#   4. Descompresión en /data/adb.
#   5. Limpieza temporal y reinicio.
#

set -e  # Detener el script ante cualquier error

BACKUP_FILE="$1"

if [[ -z "$BACKUP_FILE" ]]; then
  echo "❌ Debes indicar el fichero de backup."
  echo "Uso: ./restore_magisk.sh magisk-backup-YYYYMMDD-HHMMSS.tgz"
  exit 1
fi

if [[ ! -f "$BACKUP_FILE" ]]; then
  echo "❌ No se encuentra el fichero $BACKUP_FILE"
  exit 1
fi

echo "🔌 Verificando conexión ADB..."
ADB_STATE=$(adb get-state 2>/dev/null || true)

if [[ "$ADB_STATE" != "device" ]]; then
  echo "❌ No hay un dispositivo Android activo en modo ADB."
  echo "   Asegúrate de NO estar en fastboot ni recovery."
  exit 1
fi

echo "✅ Dispositivo detectado correctamente."

echo "-----------------------------------------------------------"
echo "🔍 Verificando acceso root y existencia de /data/adb..."
adb shell su -c "ls /data/adb" >/dev/null 2>&1 || {
  echo "❌ No se puede acceder a /data/adb con root."
  echo "   Asegúrate de tener Magisk funcional antes de restaurar."
  exit 1
}

echo "✅ Magisk activo y /data/adb accesible."
echo "-----------------------------------------------------------"

echo "📤 Subiendo archivo de backup al dispositivo..."
adb push "$BACKUP_FILE" /data/local/tmp/magisk-backup.tgz

echo "📦 Restaurando contenido en /data/adb..."
adb shell "su -c 'tar -xzf /data/local/tmp/magisk-backup.tgz -C / && rm /data/local/tmp/magisk-backup.tgz'"

echo "-----------------------------------------------------------"
echo "🔁 Reiniciando el dispositivo para aplicar la restauración..."
adb reboot

echo "✅ Restauración completada con éxito."
echo "   Magisk, módulos y configuración deberían cargarse tras el reinicio."

