#!/usr/bin/env python3
"""
Recalcula manifest.json: SHA-256 y tamaño de cada JSON, y la versión (fecha de hoy).

Uso, después de editar cualquier archivo:  python3 herramientas/manifest.py
En Windows sin Python:                     .\\herramientas\\manifest.ps1
"""
import datetime
import hashlib
import json
import pathlib
import sys

RAIZ = pathlib.Path(__file__).resolve().parent.parent
MANIFIESTO = RAIZ / "manifest.json"


def main():
    archivos = []
    for ruta in sorted(p for patron in ("*.json", "formulas/*.json", "guides/*.json") for p in RAIZ.glob(patron)):
        if ruta == MANIFIESTO:
            continue
        # Siempre con LF y sin BOM: así el SHA-256 es el mismo en Windows, en Linux y en GitHub
        texto = ruta.read_bytes().decode("utf-8-sig").replace("\r\n", "\n")
        try:
            json.loads(texto)
        except ValueError as e:
            sys.exit(f"{ruta.relative_to(RAIZ)} está mal escrito: {e}")
        datos = texto.encode("utf-8")
        archivos.append({"path": ruta.relative_to(RAIZ).as_posix(), "sha256": hashlib.sha256(datos).hexdigest(), "bytes": len(datos)})
    archivos.sort(key=lambda a: a["path"])

    viejo = json.loads(MANIFIESTO.read_text(encoding="utf-8-sig")) if MANIFIESTO.exists() else {}
    if viejo.get("files") == archivos:
        print(f"Sin cambios: sigue la versión {viejo['version']}")
        return
    hoy = datetime.date.today()
    version = f"{hoy.year}.{hoy.month}.{hoy.day}"
    anterior = viejo.get("version", "")
    if anterior == version or anterior.startswith(version + "."):
        n = int(anterior[len(version) + 1:] or 0) if anterior != version else 0
        version = f"{version}.{n + 1}"
    nuevo = {"schema": 1, "version": version, "minAppVersion": viejo.get("minAppVersion", 1), "files": archivos}
    MANIFIESTO.write_bytes((json.dumps(nuevo, ensure_ascii=False, indent=2) + "\n").encode("utf-8"))
    print(f"manifest.json: versión {version}, {len(archivos)} archivos")


if __name__ == "__main__":
    main()
