# Despliegue en AWS (plan gratuito)

> Objetivos: OE4 y OE6 (prototipo accesible para las pruebas con usuarios). Lineamientos de seguridad: OE3.
> El despliegue en la nube es opcional: el anteproyecto no lo exige.

Una sola máquina ejecuta MySQL, el mock de la API UTP, la API ActitUd y el sitio web (https). **Solo se usan estudiantes simulados; nunca cargar cédulas reales.**

## 1. En la consola de AWS

1. Activar **MFA** en la cuenta raíz y crear un **presupuesto con alerta** (Billing → Budgets).
2. EC2 → **Launch instance**: Ubuntu Server 24.04 LTS, tipo **t3.small** (2 GB; confirmar que el plan gratuito lo permita), disco gp3 de 20 GB.
3. Reglas de entrada (security group): **80** y **443** desde cualquier lugar; **22** solo para conectarse (con EC2 Instance Connect, el rango de ese servicio en la región; con SSH propio, solo la IP personal). Ningún otro puerto.
4. EC2 → **Elastic IPs** → asignar una y asociarla a la instancia. Con la IP `3.14.15.92`, el dominio gratuito es `3-14-15-92.sslip.io`.

## 2. En la máquina (botón Connect)

```bash
sudo apt-get update && sudo apt-get install -y docker.io docker-compose-v2 docker-buildx git
# Memoria de intercambio, para compilar el sitio sin quedarse sin RAM
sudo fallocate -l 2G /swapfile && sudo chmod 600 /swapfile && sudo mkswap /swapfile && sudo swapon /swapfile
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab

git clone -b dev_juan https://github.com/Juanchox09/zonactitUd.git && cd zonactitUd

# Crear .env con claves nuevas. Cambiar DOMINIO por el propio.
cp deploy/.env.example .env && chmod 600 .env
for k in MYSQL_ROOT_PASSWORD CLAVE_BD_ACTITUD CLAVE_BD_UTP UTP_CLIENT_SECRET CLAVE_SESION CLAVE_ANONIMIZACION ADMIN_CONTRASENA; do
  sed -i "s/^$k=.*/$k=$(openssl rand -hex 24)/" .env
done
sed -i "s/^DOMINIO=.*/DOMINIO=3-14-15-92.sslip.io/" .env

sudo docker compose -f docker-compose.prod.yml up -d --build
sudo docker compose -f docker-compose.prod.yml exec api python -m scripts.sembrar_reporteria
grep ADMIN_CONTRASENA .env   # contraseña del usuario "admin" del panel
```

Abrir `https://<DOMINIO>`. El certificado puede tardar un par de minutos la primera vez.

## 3. Uso y mantenimiento

| Tarea | Comando (con `sudo docker compose -f docker-compose.prod.yml` delante) |
|---|---|
| Ver estado | `ps` |
| Ver errores | `logs --tail 50 web api` |
| Actualizar tras un cambio | `git pull`, luego `up -d --build` |
| Antes de las pruebas de campo (sin historial simulado) | `exec api python -m scripts.sembrar_reporteria --reiniciar --sin-historial` |

- **Las claves de `.env` se fijan la primera vez.** Cambiar después las de MySQL o `ADMIN_CONTRASENA` no actualiza la base ya creada. No perder el archivo.
- **Costo:** se descuenta de los créditos; revisar Billing cada semana. El plan gratuito termina al agotarse los créditos o el 15 de junio de 2027, y con él el acceso: exportar antes lo que haga falta.
- **Al terminar la tesis:** terminar la instancia y liberar la Elastic IP.
- Si falla el certificado de `sslip.io`, usar un dominio propio que apunte a la Elastic IP.
