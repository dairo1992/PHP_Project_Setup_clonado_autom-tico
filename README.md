# 🚀 Setup PHP Project Script

**Script inteligente para configurar automáticamente proyectos PHP con Apache en Ubuntu**

Un script bash que automatiza completamente la configuración de nuevos proyectos PHP con Apache, incluyendo:
- 📁 Creación de proyectos vacíos con archivos de prueba
- 📦 **Clonado automático de repositorios Git** con detección inteligente de nombres
- 🌐 Configuración de virtual hosts y dominios locales
- ⚙️ Ejemplos funcionales con consumo de APIs

---

## 📋 Tabla de Contenidos

- [Requisitos](#-requisitos)
- [Instalación](#-instalación)
- [Uso Básico](#-uso-básico)
- [🆕 **Nuevo**: Clonado de Repositorios](#-clonado-de-repositorios)
- [Características](#-características)
- [Ejemplos](#-ejemplos)
- [Estructura Creada](#-estructura-creada)
- [Solución de Problemas](#-solución-de-problemas)
- [Comandos Útiles](#-comandos-útiles)
- [FAQ](#-faq)

---

## 🔧 Requisitos

### Sistema Operativo
- Ubuntu 20.04+ (probado en Ubuntu 24.04)

### Software Requerido
- **PHP 8.3+** con extensiones:
  - php-cli
  - php-curl
  - php-json
  - php-mbstring
  - php-xml
- **Apache 2.4+**
- **libapache2-mod-php8.3**
- **Git** (requerido solo para clonar repositorios)
- Permisos de sudo

### Verificar Requisitos
```bash
# Verificar PHP
php --version

# Verificar Apache
apache2 -v

# Verificar módulo PHP en Apache
apache2ctl -M | grep php

# Verificar Git (para clonar repositorios)
git --version
```

---

## ⬇️ Instalación

### 1. Descargar el Script
El script ya está ubicado en:
```bash
~/Documentos/setup-php-project.sh
```

### 2. Verificar Permisos
```bash
chmod +x ~/Documentos/setup-php-project.sh
```

### 3. Alias (Opcional pero Recomendado)
Ya está configurado el alias `setup-php`. Si no funciona, agrégalo manualmente:
```bash
echo 'alias setup-php="~/Documentos/setup-php-project.sh"' >> ~/.bashrc
source ~/.bashrc
```

---

## 🚀 Uso Básico

### Sintaxis
```bash
# Modo 1: Proyecto vacío
setup-php nombre_proyecto

# Modo 2: Clonar repositorio (nombre automático)
setup-php https://github.com/usuario/mi-repo.git

# Modo 3: Nombre personalizado + repositorio
setup-php mi_proyecto https://github.com/usuario/mi-repo.git
```

### Ejemplos Rápidos
```bash
# 1. Crear un proyecto vacío llamado "mi_tienda"
setup-php mi_tienda

# 2. Clonar repositorio (nombre: "laravel-blog")
setup-php https://github.com/usuario/laravel-blog.git

# 3. Clonar con nombre personalizado
setup-php mi_blog https://github.com/usuario/cualquier-repo.git

# Acceder al proyecto
# En navegador: http://mi_tienda.test (o nombre correspondiente)
# Por terminal: curl http://mi_tienda.test
```

---

## 📦 Clonado de Repositorios

### 🤖 Detección Inteligente

El script detecta automáticamente si el parámetro es una URL de repositorio:

```bash
# ✅ URLs soportadas
setup-php https://github.com/usuario/proyecto.git
setup-php git@github.com:usuario/proyecto.git
setup-php https://gitlab.com/usuario/proyecto.git
setup-php https://bitbucket.org/usuario/proyecto.git
```

### 🎯 Extracción Automática de Nombres

| URL del Repositorio | Nombre Extraído |
|---------------------|------------------|
| `https://github.com/user/Mi-Proyecto.git` | `mi-proyecto` |
| `git@github.com:dev/API_REST.git` | `api_rest` |
| `https://gitlab.com/team/Blog-Personal.git` | `blog-personal` |

### ⚙️ Proceso de Clonado

1. **Verificación**: Comprueba que Git esté instalado
2. **Limpieza**: Remueve directorio existente si es necesario
3. **Clonado**: Descarga el repositorio en directorio temporal
4. **Movimiento**: Traslada el contenido a `/var/www/nombre_proyecto`
5. **Limpieza Git**: Remueve la configuración `.git` del proyecto
6. **Permisos**: Asigna permisos correctos al usuario actual

### 🛡️ Manejo de Errores

- Si falla el clonado, crea un directorio vacío como respaldo
- Valida URLs antes de intentar el clonado
- Informa errores de conectividad o permisos

---

## ✨ Características

### ✅ Lo que hace automáticamente:

1. **Crea/Clona el Proyecto**
   - 📁 Directorio vacío en `/var/www/nombre_proyecto` (modo tradicional)
   - 📦 Clonado de repositorio Git (modo repositorio)
   - Permisos correctos para el usuario actual
   - Limpieza automática de configuración Git

2. **Configura Apache**
   - Virtual Host personalizado
   - DocumentRoot apuntando al proyecto
   - Configuración de directorio con permisos

3. **Dominio Local**
   - Agrega `nombre_proyecto.test` al `/etc/hosts`
   - Resolución DNS local automática

4. **Contenido del Proyecto**
   - 📄 `index.php` funcional (solo proyectos vacíos)
   - 🔗 Ejemplo de consumo de API (solo proyectos vacíos)
   - 📦 Respeta contenido del repositorio clonado
   - Información del sistema PHP

5. **Activación del Sitio**
   - Habilita el sitio en Apache
   - Recarga la configuración automáticamente

### 🛡️ Verificaciones de Seguridad:
- Valida parámetros de entrada y detecta URLs automáticamente
- Verifica que Git esté instalado cuando se requiere clonar
- Valida URLs de repositorios antes del clonado
- Verifica si el directorio ya existe y maneja conflictos
- Comprueba duplicados en `/etc/hosts`
- No sobrescribe configuraciones existentes sin avisar
- Remueve configuración sensible de Git (`.git` folder)

---

## 📖 Ejemplos

### 📁 Proyectos Vacíos (Modo Tradicional)

```bash
# E-commerce desde cero
setup-php tienda_online

# Blog personal
setup-php blog_personal

# API REST
setup-php api_usuarios

# Panel administrativo
setup-php panel_admin

# Aplicación web
setup-php webapp_empresa
```

### 📦 Proyectos desde Repositorios

```bash
# Laravel desde repositorio oficial
setup-php https://github.com/laravel/laravel.git
# ➡️ Creará: /var/www/laravel con dominio laravel.test

# CodeIgniter 4
setup-php https://github.com/codeigniter4/CodeIgniter4.git
# ➡️ Creará: /var/www/codeigniter4 con dominio codeigniter4.test

# WordPress
setup-php mi_wordpress https://github.com/WordPress/WordPress.git
# ➡️ Creará: /var/www/mi_wordpress con dominio mi_wordpress.test

# Proyecto propio
setup-php https://github.com/miusuario/mi-proyecto-php.git
# ➡️ Creará: /var/www/mi-proyecto-php con dominio mi-proyecto-php.test

# Con nombre personalizado
setup-php mi_tienda https://github.com/usuario/ecommerce-template.git
# ➡️ Creará: /var/www/mi_tienda con dominio mi_tienda.test
```

### 🔗 URLs SSH y HTTPS

```bash
# GitHub SSH
setup-php git@github.com:usuario/proyecto.git

# GitLab HTTPS
setup-php https://gitlab.com/usuario/proyecto.git

# Bitbucket
setup-php https://bitbucket.org/usuario/proyecto.git

# Repositorio privado con autenticación SSH
setup-php git@gitlab.com:empresa/proyecto-privado.git
```

### Verificar Proyectos Creados

```bash
# Listar proyectos en /var/www
ls -la /var/www/

# Ver sitios habilitados en Apache
sudo a2ensite
ls -la /etc/apache2/sites-enabled/

# Ver dominios configurados
grep "\.test" /etc/hosts
```

### Probar Funcionalidad

```bash
# Probar con curl
curl http://mi_tienda.test

# Ver logs en tiempo real
sudo tail -f /var/log/apache2/error.log

# Verificar estado de Apache
sudo systemctl status apache2
```

---

## 📁 Estructura Creada

### 📁 Directorio del Proyecto (Modo Vacío)
```
/var/www/nombre_proyecto/
├── index.php              # Archivo de prueba con API
└── (aquí agregarás tus archivos PHP)
```

### 📦 Directorio del Proyecto (Modo Repositorio)
```
/var/www/nombre_proyecto/
├── (contenido clonado del repositorio)
├── composer.json          # Si existe en el repo
├── src/                   # Si existe en el repo
├── public/                # Si existe en el repo
├── index.php              # Si existe en el repo
└── README.md              # Si existe en el repo

# NOTA: NO se crea index.php de prueba
# Se respeta completamente el contenido del repositorio
```

### Configuración Apache
```
/etc/apache2/sites-available/nombre_proyecto.conf
/etc/apache2/sites-enabled/nombre_proyecto.conf -> ../sites-available/nombre_proyecto.conf
```

### Archivo Hosts
```
# Entrada agregada a /etc/hosts
127.0.0.1   nombre_proyecto.test
```

### Ejemplo del index.php Creado

```php
<?php
echo "<h1>🎉 Proyecto PHP: nombre_proyecto</h1>";
echo "<p>✅ PHP " . phpversion() . " funcionando correctamente</p>";
echo "<p>📅 Fecha: " . date('Y-m-d H:i:s') . "</p>";

// Ejemplo de consumo de API
echo "<h2>🔗 Prueba de API</h2>";
$api_url = "https://jsonplaceholder.typicode.com/users/1";
$ch = curl_init();
curl_setopt($ch, CURLOPT_URL, $api_url);
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
$response = curl_exec($ch);
$http_code = curl_getinfo($ch, CURLINFO_HTTP_CODE);
curl_close($ch);

if ($http_code == 200) {
    $data = json_decode($response, true);
    echo "<div style='background: #e8f5e8; padding: 15px; border-radius: 5px;'>";
    echo "<strong>✅ API Response:</strong><br>";
    echo "Usuario: " . htmlspecialchars($data['name']) . "<br>";
    echo "Email: " . htmlspecialchars($data['email']) . "<br>";
    echo "Website: " . htmlspecialchars($data['website']);
    echo "</div>";
} else {
    echo "<div style='background: #ffe8e8; padding: 15px; border-radius: 5px;'>";
    echo "❌ Error al consumir API: HTTP $http_code";
    echo "</div>";
}
?>
```

---

## 🔧 Solución de Problemas

### Error: "Permission denied"
```bash
# Verificar permisos del script
ls -la ~/Documentos/setup-php-project.sh

# Dar permisos de ejecución
chmod +x ~/Documentos/setup-php-project.sh
```

### Error: "Command not found"
```bash
# Usar ruta completa
~/Documentos/setup-php-project.sh mi_proyecto

# O reconfigurar alias
echo 'alias setup-php="~/Documentos/setup-php-project.sh"' >> ~/.bashrc
source ~/.bashrc
```

### Error: "Site already exists"
```bash
# Verificar sitios existentes
sudo a2ensite

# Deshabilitar sitio existente si es necesario
sudo a2dissite nombre_proyecto
```

### Error: "404 Not Found"
```bash
# Verificar que el sitio esté habilitado
ls -la /etc/apache2/sites-enabled/ | grep nombre_proyecto

# Verificar archivo hosts
grep "nombre_proyecto.test" /etc/hosts

# Recargar Apache
sudo systemctl reload apache2
```

### Error: "PHP no ejecuta, muestra código"
```bash
# Verificar módulo PHP
apache2ctl -M | grep php

# Si no aparece, instalar módulo
sudo apt install libapache2-mod-php8.3
sudo systemctl reload apache2
```

---

## 🛠️ Comandos Útiles

### Gestión de Proyectos

```bash
# Crear proyecto vacío
setup-php nombre_proyecto

# Clonar repositorio (nombre automático)
setup-php https://github.com/usuario/repo.git

# Clonar con nombre personalizado
setup-php mi_proyecto https://github.com/usuario/repo.git

# Ver todos los proyectos
ls -la /var/www/

# Acceder al directorio del proyecto
cd /var/www/nombre_proyecto

# Editar archivos (proyectos vacíos)
nano /var/www/nombre_proyecto/index.php

# Ver contenido de repositorio clonado
ls -la /var/www/nombre_proyecto/
cat /var/www/nombre_proyecto/README.md
```

### Gestión de Apache

```bash
# Ver sitios habilitados
sudo a2ensite

# Habilitar un sitio
sudo a2ensite nombre_proyecto

# Deshabilitar un sitio
sudo a2dissite nombre_proyecto

# Recargar configuración
sudo systemctl reload apache2

# Ver logs
sudo tail -f /var/log/apache2/error.log
sudo tail -f /var/log/apache2/access.log
```

### Limpieza de Proyectos

```bash
# Eliminar proyecto completamente
sudo a2dissite nombre_proyecto
sudo rm /etc/apache2/sites-available/nombre_proyecto.conf
sudo rm -rf /var/www/nombre_proyecto
sudo sed -i '/nombre_proyecto.test/d' /etc/hosts
sudo systemctl reload apache2
```

---

## ❓ FAQ

### ¿Puedo usar nombres con guiones?
**Sí.** Ejemplos válidos:
- `mi-proyecto`
- `tienda-online`
- `api-usuarios`

### ¿Puedo usar nombres con números?
**Sí.** Ejemplos válidos:
- `proyecto2024`
- `tienda123`
- `api_v2`

### ¿Qué pasa si el proyecto ya existe?
El script detecta si el directorio existe y no lo sobrescribe, pero continúa con la configuración de Apache y hosts.

### ¿Cómo cambio el puerto?
Por defecto usa el puerto 80. Para cambiarlo, edita manualmente el archivo de configuración:
```bash
sudo nano /etc/apache2/sites-available/nombre_proyecto.conf
# Cambiar *:80 por *:8080 (por ejemplo)
```

### ¿Puedo usar HTTPS?
El script configura HTTP básico. Para HTTPS necesitarías configurar SSL manualmente:
```bash
sudo a2enmod ssl
# Configurar certificado SSL
```

### ¿Funciona con otros sistemas?
Está diseñado específicamente para Ubuntu con Apache. Para otros sistemas necesitarías adaptar los comandos.

### ¿Cómo actualizo PHP?
El script usa la versión de PHP instalada en el sistema. Para actualizar:
```bash
sudo apt update
sudo apt upgrade php8.3*
```

### ¿Qué pasa si no tengo Git instalado?
El script detecta automáticamente cuando necesitas Git y te avisa cómo instalarlo:
```bash
sudo apt update && sudo apt install git
```

### ¿Puedo clonar repositorios privados?
**Sí**, siempre que tengas configuradas las credenciales:
```bash
# Con SSH (recomendado para repos privados)
setup-php git@github.com:usuario/repo-privado.git

# Configurar SSH keys previamente
ssh-keygen -t ed25519 -C "tu-email@example.com"
```

### ¿Qué pasa con la configuración Git del repo?
El script **remueve automáticamente** la carpeta `.git` del proyecto clonado para evitar conflictos. Si quieres mantener el historial Git:
```bash
# Clonar manualmente y luego usar el script
git clone https://github.com/usuario/repo.git /var/www/mi_proyecto
setup-php mi_proyecto  # Solo configurará Apache y hosts
```

### ¿Puedo usar ramas específicas?
Actualmente el script clona la rama principal. Para ramas específicas, clona manualmente:
```bash
git clone -b nombre_rama https://github.com/usuario/repo.git /tmp/mi_repo
sudo mv /tmp/mi_repo /var/www/mi_proyecto
setup-php mi_proyecto  # Configurar Apache
```

---

## 📊 Estadísticas de Uso

### Proyectos Actuales Configurados
```bash
# Ver proyectos existentes
ls -la /var/www/ | grep dairo-barrios

# Ver dominios configurados
grep "\.test" /etc/hosts
```

### Rendimiento
- ⚡ Configuración completa en ~5 segundos
- 🔄 Sin necesidad de reiniciar Apache (solo reload)
- 💾 Espacio mínimo requerido por proyecto: ~1MB

---

## 🤝 Contribución

### Reportar Problemas
Si encuentras algún error, documenta:
1. Comando ejecutado
2. Mensaje de error completo
3. Versión de Ubuntu: `lsb_release -a`
4. Versión de PHP: `php --version`
5. Versión de Apache: `apache2 -v`

### Mejoras Sugeridas
- Soporte para HTTPS automático
- Configuración de bases de datos
- Templates de proyectos específicos
- Integración con Composer
- 🆕 **Implementado**: Clonado automático de repositorios Git
- 🆕 **Implementado**: Detección inteligente de nombres de proyecto
- Soporte para ramas específicas en repositorios
- Configuración automática de Composer después del clonado
- Soporte para repositorios con subfolder como DocumentRoot

---

## 📄 Licencia

Script libre para uso personal y comercial.

---

## 📞 Soporte

Para soporte o consultas:
- Ubicación del script: `~/Documentos/setup-php-project.sh`
- Logs de Apache: `/var/log/apache2/error.log`
- Configuración: `/etc/apache2/sites-available/`

---

**¡Feliz desarrollo con PHP! 🐘✨**