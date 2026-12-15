# MySQL lo ejecuta una sola vez, al crear la base: cambia las claves de desarrollo de 00-bases.sql.
mysql -uroot -p"$MYSQL_ROOT_PASSWORD" <<SQL
ALTER USER 'actitud'@'%' IDENTIFIED BY '$CLAVE_BD_ACTITUD';
ALTER USER 'utp_mock'@'%' IDENTIFIED BY '$CLAVE_BD_UTP';
SQL
