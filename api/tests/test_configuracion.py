"""En un servidor (ENTORNO=produccion) la API no arranca con las claves de desarrollo (OE3)."""
import pytest
from pydantic import ValidationError

from app.config import Configuracion

PROPIAS = {"clave_sesion": "a" * 48, "clave_anonimizacion": "b" * 48, "admin_contrasena": "c" * 48,
           "utp_client_secret": "d" * 48}


def test_en_produccion_con_claves_propias_arranca():
    assert Configuracion(_env_file=None, entorno="produccion", **PROPIAS).entorno == "produccion"


@pytest.mark.parametrize("campo", sorted(PROPIAS))
def test_en_produccion_se_rechaza_cada_clave_de_desarrollo(campo):
    por_defecto = Configuracion.model_fields[campo].default
    with pytest.raises(ValidationError, match=campo.upper()):
        Configuracion(_env_file=None, entorno="produccion", **{**PROPIAS, campo: por_defecto})
