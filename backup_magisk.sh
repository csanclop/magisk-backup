#!/bin/bash
# ============================================================
# 🔹 MAGISK BACKUP SCRIPT
# ------------------------------------------------------------
# Este script crea una copia comprimida de toda la carpeta
# /data/adb de tu dispositivo Android rooteado con Magisk.
# /data/adb contiene:
#   - Configuración de Magisk
#   - Módulos instalados
#   - Políticas de superusuario
#   - Archivos de logs y runtime de Magisk
#
# 🧭 IMPORTANTE: Lee atentamente los pasos previos antes de ejecutar.
# ============================================================

echo "============================================================"
echo " 🧭 PASOS PREVIOS (EJECÚTALOS SOLO UNA VEZ) "
echo "============================================================"
echo ""
echo "1️⃣ En tu móvil, ve a Ajustes → Opciones de desarrollador y activa:"
echo "   ✅ Depuración USB"
echo ""
echo "2️⃣ Conecta el móvil por USB y ejecuta en este ordenador:"
echo "   adb kill-server"
echo "   adb start-server"
echo "   adb devices"
echo "   (Debe aparecer tu dispositivo en la lista, autorízalo si lo pide)"
echo ""
echo "3️⃣ Abre Magisk en el móvil y configura:"
echo "   ⚙️ SuperUserAccess → ADB Only"
echo "   ⚙️ En la pestaña SuperUser, marca el toggle para [SharedUID] Shell"
echo "   ⚙️ En la ventana de Mount Namespace Mode selecciona → Global Namespace"
echo ""
echo "4️⃣ Verifica acceso root desde este PC:"
echo "   adb shell"
echo "   su -c id"
echo "   (Debe mostrar: uid=0(root) gid=0(root) ...)"
echo ""
echo "5️⃣ No ejecutes este script en modo fastboot ni recovery."
echo ""

read -p "¿Confirmas que has seguido los pasos anteriores? (y/n): " confirm
if [[ "$confirm" != "y" ]]; then
  echo "❌ Operación cancelada. Ejecuta cuando tengas todo configurado."
  exit 1
fi

# ------------------------------------------------------------
# Realizamos una comprobación rápida de acceso root
# ------------------------------------------------------------
echo "🔍 Comprobando acceso root vía adb..."
adb shell su -c "ls /data/adb" >/dev/null 2>&1
if [[ $? -ne 0 ]]; then
  echo "❌ No se puede acceder a /data/adb. Verifica Magisk y permisos root."
  exit 1
fi

# ------------------------------------------------------------
# Realizamos la copia de seguridad
# ------------------------------------------------------------
BACKUP_NAME="magisk-backup-$(date +%Y%m%d-%H%M%S).tar.gz"

echo "📦 Copiando carpeta /data/adb del dispositivo..."
adb shell su -c "tar czf /data/local/tmp/${BACKUP_NAME} -C /data adb"

echo "📥 Descargando el backup al PC..."
adb pull "/data/local/tmp/${BACKUP_NAME}" "./${BACKUP_NAME}"

echo "🧹 Limpiando archivo temporal en el dispositivo..."
adb shell su -c "rm /data/local/tmp/${BACKUP_NAME}"

echo ""
echo "✅ Backup completado: ${BACKUP_NAME}"
echo "Guárdalo en un lugar seguro."
echo "============================================================"
