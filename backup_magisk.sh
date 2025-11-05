#!/bin/bash
#
# 🧱 backup_magisk.sh
# --------------------
# Crea una copia comprimida de /data/adb (Magisk, módulos y configuración)
# desde un dispositivo Android conectado por USB.
#
# ⚠️ IMPORTANTE:
# - No ejecutar este script en modo FASTBOOT ni RECOVERY.
# - El dispositivo debe estar encendido, con Android cargado y Magisk activo.
#
# Este script realiza:
#   1. Verificación de conexión ADB.
#   2. Verificación de acceso root con Magisk.
#   3. Compresión de /data/adb.
#   4. Copia del backup al PC.
#   5. Limpieza temporal del dispositivo.
#

set -e  # Detener el script ante cualquier error

BACKUP_FILE="magisk-backup-$(date +%Y%m%d-%H%M%S).tgz"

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
  echo "   Asegúrate de tener Magisk funcional antes de continuar."
  exit 1
}

echo "✅ Magisk activo y /data/adb accesible."
echo "-----------------------------------------------------------"

echo "📦 Creando backup temporal en /data/local/tmp/magisk-backup.tgz..."
adb shell "su -c 'tar -czf /data/local/tmp/magisk-backup.tgz /data/adb'"

echo "📤 Copiando backup al ordenador..."
adb pull /data/local/tmp/magisk-backup.tgz "./${BACKUP_FILE}"

echo "🧹 Limpiando archivo temporal..."
adb shell "su -c 'rm /data/local/tmp/magisk-backup.tgz'"

echo "-----------------------------------------------------------"
echo "✅ Backup completado correctamente."
echo "   Archivo guardado en: $(pwd)/${BACKUP_FILE}"
echo "-----------------------------------------------------------"
echo "💡 Consejo: Guarda este archivo en un sitio seguro."

