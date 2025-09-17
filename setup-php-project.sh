#!/bin/bash

# Script para configurar un nuevo proyecto PHP con Apache
# Uso: ./setup-php-project.sh <nombre_proyecto|url_repositorio> [url_repositorio]

if [ $# -eq 0 ]; then
    echo "❌ Error: Debes proporcionar al menos un parámetro"
    echo "📖 Uso: $0 <nombre_proyecto|url_repositorio> [url_repositorio]"
    echo "📖 Ejemplos:"
    echo "   $0 mi_nuevo_proyecto                                    # Proyecto vacío"
    echo "   $0 https://github.com/usuario/mi-repo.git               # Clonar repo (nombre automático)"
    echo "   $0 mi_proyecto https://github.com/usuario/mi-repo.git   # Nombre personalizado + repo"
    exit 1
fi

# Función para extraer nombre del repositorio de una URL
extract_repo_name() {
    local url="$1"
    local repo_name
    
    # Manejar URLs SSH (git@github.com:usuario/repo.git)
    if [[ "$url" =~ ^git@ ]]; then
        repo_name=$(echo "$url" | sed 's/.*[:\/]\([^/]*\)\.git$/\1/')
    else
        # Manejar URLs HTTPS y otros formatos
        repo_name=$(basename "$url" .git)
    fi
    
    # Limpiar caracteres especiales y convertir a formato válido para nombres de directorio
    repo_name=$(echo "$repo_name" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9._-]/_/g')
    
    echo "$repo_name"
}

# Función para verificar si una cadena es una URL
is_url() {
    local string="$1"
    if [[ "$string" =~ ^https?:// ]] || [[ "$string" =~ ^git@ ]] || [[ "$string" =~ \.git$ ]]; then
        return 0  # Es una URL
    else
        return 1  # No es una URL
    fi
}

# Determinar PROJECT_NAME y REPO_URL basado en los parámetros
if [ $# -eq 1 ]; then
    if is_url "$1"; then
        # Solo se pasó una URL, extraer nombre automáticamente
        REPO_URL="$1"
        PROJECT_NAME=$(extract_repo_name "$1")
        echo "🎯 Detectada URL de repositorio. Nombre del proyecto extraído: $PROJECT_NAME"
    else
        # Solo se pasó un nombre de proyecto
        PROJECT_NAME="$1"
        REPO_URL=""
    fi
elif [ $# -eq 2 ]; then
    # Se pasaron dos parámetros: nombre personalizado + URL
    PROJECT_NAME="$1"
    REPO_URL="$2"
    if ! is_url "$2"; then
        echo "⚠️  Advertencia: El segundo parámetro no parece ser una URL válida: $2"
    fi
else
    echo "❌ Error: Demasiados parámetros"
    exit 1
fi
PROJECT_DIR="/var/www/$PROJECT_NAME"
DOMAIN_NAME="$PROJECT_NAME.test"
APACHE_CONFIG="/etc/apache2/sites-available/$PROJECT_NAME.conf"

echo "🚀 Configurando proyecto PHP: $PROJECT_NAME"
if [ -n "$REPO_URL" ] && [ $# -eq 1 ]; then
    echo "🤖 Nombre del proyecto detectado automáticamente desde la URL"
fi
echo ""

# Verificar si git está instalado cuando se proporciona una URL de repositorio
if [ -n "$REPO_URL" ]; then
    if ! command -v git &> /dev/null; then
        echo "❌ Error: Git no está instalado y es requerido para clonar repositorios"
        echo "🔧 Instala Git con: sudo apt update && sudo apt install git"
        exit 1
    fi
fi

# 1. Crear directorio del proyecto o clonar repositorio
if [ -n "$REPO_URL" ]; then
    # Si se proporciona URL de repositorio, clonar
    echo "📦 Clonando repositorio desde: $REPO_URL"
    if [ -d "$PROJECT_DIR" ]; then
        echo "⚠️  El directorio ya existe: $PROJECT_DIR"
        echo "🗑️  Eliminando directorio existente..."
        sudo rm -rf "$PROJECT_DIR"
    fi
    
    # Clonar en directorio temporal y mover
    TEMP_DIR="/tmp/${PROJECT_NAME}_clone"
    if [ -d "$TEMP_DIR" ]; then
        rm -rf "$TEMP_DIR"
    fi
    
    echo "📥 Clonando repositorio..."
    git clone "$REPO_URL" "$TEMP_DIR"
    
    if [ $? -eq 0 ]; then
        echo "✅ Repositorio clonado exitosamente"
        sudo mv "$TEMP_DIR" "$PROJECT_DIR"
        sudo chown -R $USER:$USER "$PROJECT_DIR"
        # Remover directorio .git si existe
        sudo rm -rf "$PROJECT_DIR/.git"
        echo "🔧 Configuración de Git removida del proyecto"
    else
        echo "❌ Error al clonar el repositorio"
        echo "📁 Creando directorio vacío en su lugar..."
        sudo mkdir -p "$PROJECT_DIR"
        sudo chown $USER:$USER "$PROJECT_DIR"
    fi
else
    # Comportamiento original: crear directorio vacío
    if [ ! -d "$PROJECT_DIR" ]; then
        echo "📁 Creando directorio: $PROJECT_DIR"
        sudo mkdir -p "$PROJECT_DIR"
        sudo chown $USER:$USER "$PROJECT_DIR"
    else
        echo "📁 El directorio ya existe: $PROJECT_DIR"
    fi
fi

# 2. Crear configuración de Apache
echo "⚙️  Creando configuración de Apache..."
sudo tee "$APACHE_CONFIG" > /dev/null <<EOF
<VirtualHost *:80>
    ServerName $DOMAIN_NAME
    DocumentRoot $PROJECT_DIR
    ErrorLog \${APACHE_LOG_DIR}/error.log
    CustomLog \${APACHE_LOG_DIR}/access.log combined
    
    <Directory $PROJECT_DIR>
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>
</VirtualHost>
EOF

# 3. Habilitar el sitio
echo "🔗 Habilitando sitio en Apache..."
sudo a2ensite "$PROJECT_NAME"

# 4. Agregar al archivo hosts
if ! grep -q "$DOMAIN_NAME" /etc/hosts; then
    echo "🌐 Agregando $DOMAIN_NAME al archivo hosts..."
    echo "127.0.0.1   $DOMAIN_NAME" | sudo tee -a /etc/hosts
else
    echo "🌐 El dominio ya existe en hosts: $DOMAIN_NAME"
fi

# 5. Crear archivo index.php de prueba (solo si no se clonó un repositorio)
if [ -z "$REPO_URL" ]; then
    if [ ! -f "$PROJECT_DIR/index.php" ]; then
        echo "📄 Creando archivo index.php de prueba..."
        cat > "$PROJECT_DIR/index.php" <<EOF
<?php
echo "<h1>🎉 Proyecto PHP: $PROJECT_NAME</h1>";
echo "<p>✅ PHP " . phpversion() . " funcionando correctamente</p>";
echo "<p>📅 Fecha: " . date('Y-m-d H:i:s') . "</p>";

// Ejemplo de consumo de API
echo "<h2>🔗 Prueba de API</h2>";
\$api_url = "https://jsonplaceholder.typicode.com/users/1";
\$ch = curl_init();
curl_setopt(\$ch, CURLOPT_URL, \$api_url);
curl_setopt(\$ch, CURLOPT_RETURNTRANSFER, true);
\$response = curl_exec(\$ch);
\$http_code = curl_getinfo(\$ch, CURLINFO_HTTP_CODE);
curl_close(\$ch);

if (\$http_code == 200) {
    \$data = json_decode(\$response, true);
    echo "<div style='background: #e8f5e8; padding: 15px; border-radius: 5px;'>";
    echo "<strong>✅ API Response:</strong><br>";
    echo "Usuario: " . htmlspecialchars(\$data['name']) . "<br>";
    echo "Email: " . htmlspecialchars(\$data['email']) . "<br>";
    echo "Website: " . htmlspecialchars(\$data['website']);
    echo "</div>";
} else {
    echo "<div style='background: #ffe8e8; padding: 15px; border-radius: 5px;'>";
    echo "❌ Error al consumir API: HTTP \$http_code";
    echo "</div>";
}
?>
EOF
    fi
else
    echo "📦 Usando contenido del repositorio clonado (no se crea index.php de prueba)"
fi

# 6. Recargar Apache
echo "🔄 Recargando Apache..."
sudo systemctl reload apache2

echo ""
echo "✅ ¡Proyecto configurado exitosamente!"
echo "🌐 Accede a: http://$DOMAIN_NAME"
echo "📁 Directorio: $PROJECT_DIR"

if [ -n "$REPO_URL" ]; then
    echo "📦 Repositorio clonado desde: $REPO_URL"
    echo "🔄 Configuración de Git removida del proyecto"
fi

echo ""
echo "🔧 Comandos útiles:"
echo "   - Ver sitio: curl http://$DOMAIN_NAME"
echo "   - Editar archivos: cd $PROJECT_DIR"
echo "   - Logs de error: sudo tail -f /var/log/apache2/error.log"
