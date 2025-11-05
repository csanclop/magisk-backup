#!/bin/bash
# ============================================================
# 🔹 MAGISK RESTORE SCRIPT
# ------------------------------------------------------------
# Este script restaura una copia de seguridad de Magisk desde
# un archivo .tar.gz previamente creado con magisk-backup.sh.
#
# 🧭 IMPORTANTE: Lee los pasos previos igual que en el backup.
# ============================================================

echo "============================================================"
echo " 🧭 PASOS PREVIOS (EJECÚTALOS SOLO UNA VEZ) "
echo "============================================================"
echo ""
echo "1️⃣ En tu móvil, activa Depuración USB en las opciones de desarrollador."
echo "2️⃣ Conecta el móvil por USB y ejecuta en este ordenador:"
echo "   adb kill-server"
echo "   adb start-server"
echo "   adb devices"
echo "3️⃣ En Magisk configura:"
echo "   ⚙️ SuperUserAccess → ADB Only"
echo "   ⚙️ En la pestaña SuperUser, marca el toggle para [SharedUID] Shell"
echo "   ⚙️ En la ventana Mount Namespace Mode → Global Namespace"
echo "4️⃣ Verifica acceso root:"
echo "   adb shell"
echo "   su -c id"
echo "   (Debe mostrar: uid=0(root) gid=0(root))"
echo "5️⃣ No ejecutes este script en modo fastboot ni recovery."
echo ""

read -p "Introduce el nombre del archivo de backup (.tar.gz): " BACKUP_FILE
if [[ ! -f "$BACKUP_FILE" ]]; then
  echo "❌ Archivo no encontrado en el directorio actual."
  exit 1
fi

# ------------------------------------------------------------
# Verificación de acceso root
# ------------------------------------------------------------
echo "🔍 Comprobando acceso root vía adb..."
adb shell su -c "ls /data/adb" >/dev/null 2>&1
if [[ $? -ne 0 ]]; then
  echo "❌ No se puede acceder a /data/adb. Verifica Magisk y permisos root."
  exit 1
fi

# ------------------------------------------------------------
# Restauración
# ------------------------------------------------------------
echo "📤 Subiendo archivo de backup al dispositivo..."
adb push "$BACKUP_FILE" "/data/local/tmp/${BACKUP_FILE}"

echo "📂 Restaurando /data/adb..."
adb shell su -c "tar xzf /data/local/tmp/${BACKUP_FILE} -C /data"

echo "🧹 Limpiando archivo temporal..."
adb shell su -c "rm /data/local/tmp/${BACKUP_FILE}"

echo ""
echo "✅ Restauración completada correctamente."
echo "📱 Reinicia el dispositivo manualmente para aplicar los cambios."
echo "============================================================"
