# Práctica 5: Análisis de Trayectorias GROMACS (.xvg)

Este script procesa archivos de salida de GROMACS para generar gráficas de RMSD, Radio de Giro (Rg), SASA y RMSF en formato profesional (.png).

## Instrucciones de uso

Asegúrate de tener `Practica5.py`, `rmsd.xvg`, `gyrate.xvg`, `sasa.xvg` y `rmsf.xvg` en tu carpeta. Abre tu terminal y corre estos comandos en orden para preparar el entorno, instalar lo necesario y ejecutar el script:

**En Ubuntu (WSL / Linux):**
```bash
# Crear entorno, activar, instalar dependencias y ejecutar
python3 -m venv bioenv
source bioenv/bin/activate
pip install numpy matplotlib
python3 Practica5.py
```

**En Windows (CMD):**
```cmd
# Crear entorno, activar, instalar dependencias y ejecutar
python -m venv bioenv
bioenv\Scripts\activate
pip install numpy matplotlib
python Practica5.py
```
