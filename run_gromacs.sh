#!/bin/bash

# =================================================================
# Adaptado para 1OZZ y 0.25 ns de simulación de producción
# =================================================================

# 1. INSTALACIÓN (Solo si no están instalados)
sudo apt-get update
sudo apt-get install gromacs -y
sudo apt-get install grace -y

# 2. DESCARGA DE ARCHIVOS INICIALES
# CAMBIO CLAVE: Usamos 1OZZ.pdb
wget https://files.rcsb.org/download/1OZZ.pdb

# 3. PDB2GMX
# Asegúrate de seleccionar el Force Field y el modelo de agua correctos cuando se te solicite.
gmx pdb2gmx -f 1OZZ.pdb -o processed.gro -ff charmm27 -water spc -ignh

# 4. EDITCONF
echo "3" > group3.txt
gmx editconf -f processed.gro -o newbox.gro -c -d 0.5 -bt triclinic -princ < group3.txt
rm group3.txt

# 5. SOLVATE
gmx solvate -cp newbox.gro -cs spc216.gro -o solv.gro -p topol.top

# 6. NEUTRALIZACIÓN
wget http://www.mdtutorials.com/gmx/lysozyme/Files/ions.mdp
gmx grompp -f ions.mdp -c solv.gro -p topol.top -o ions.tpr

echo "13" > group13.txt
gmx genion -s ions.tpr -o solv_ions.gro -p topol.top -pname NA -nname CL -neutral < group13.txt
rm group13.txt

# 7. MINIMIZACIÓN DE ENERGÍA (EM)
wget http://www.mdtutorials.com/gmx/lysozyme/Files/minim.mdp
gmx grompp -f minim.mdp -c solv_ions.gro -p topol.top -o em.tpr
gmx mdrun -v -deffnm em 1>em.out.txt 2>em.err.txt

# Análisis de EM
echo "11 0" > edrpotential.txt
gmx energy -f em.edr -o potential.xvg < edrpotential.txt
rm edrpotential.txt
grace -hardcopy -hdevice SVG -nxy potential.xvg -printfile potential.svg

# 8. EQUILIBRACIÓN NVT
wget http://www.mdtutorials.com/gmx/lysozyme/Files/nvt.mdp
# Reducción a 5000 pasos para calibración
sed -i '5s/50000/5000/' nvt.mdp

gmx grompp -f nvt.mdp -c em.gro -r em.gro -p topol.top -o nvt.tpr
gmx mdrun -deffnm nvt 1>nvt.out.txt 2>nvt.err.txt

# Análisis de NVT (Temperatura)
echo "17 0" > edrtemperature.txt
gmx energy -f nvt.edr -o temperature.xvg < edrtemperature.txt
rm edrtemperature.txt
grace -hardcopy -hdevice SVG -nxy temperature.xvg -printfile temperature.svg

# 9. EQUILIBRACIÓN NPT
wget http://www.mdtutorials.com/gmx/lysozyme/Files/npt.mdp
# Reducción a 5000 pasos para calibración
sed -i '5s/50000/5000/' npt.mdp

gmx grompp -f npt.mdp -c nvt.gro -r nvt.gro -t nvt.cpt -p topol.top -o npt.tpr
gmx mdrun -deffnm npt 1>npt.out.txt 2>npt.err.txt

# Análisis de NPT (Presión)
echo "19 0" > edrpressure.txt
gmx energy -f npt.edr -o pressure.xvg < edrpressure.txt
rm edrpressure.txt
grace -hardcopy -hdevice SVG -nxy pressure.xvg -printfile pressure.svg

# Análisis de NPT (Densidad)
echo "25 0" > edrdensity.txt
gmx energy -f npt.edr -o density.xvg < edrdensity.txt
rm edrdensity.txt
grace -hardcopy -hdevice SVG -nxy density.xvg -printfile density.svg

# 10. SIMULACIÓN DE PRODUCCIÓN (MD)
wget http://www.mdtutorials.com/gmx/lysozyme/Files/md.mdp

# CAMBIO CLAVE: Ajustar a 0.25 ns.
# El archivo original tiene 500000 pasos (1 ns).
# 0.25 ns = 250,000 pasos.
sed -i '4s/500000/250000/' md.mdp

# Guardar coordenadas (xtc) cada 1000 pasos (2 ps) para 250 frames en total.
# El original guarda cada 5000/500, vamos a usar 1250/125.
sed -i '12s/5000/1250/' md.mdp
sed -i '12s/500/125/' md.mdp

gmx grompp -f md.mdp -c npt.gro -t npt.cpt -p topol.top -o md_0_1.tpr
gmx mdrun -deffnm md_0_1 1>md_0_1.out.txt 2>md_0_1.err.txt

# 11. ANÁLISIS DE RESULTADOS
# NOTA: Los índices para Protein (1), C-alpha (2) y Backbone (3) pueden variar.
# Si el script falla, revisa el archivo de topología para confirmar estos índices.

# RMSD (Protein vs Protein)
# Usar el archivo tpr y xtc generados por la simulación de producción
echo "3 3" > rmsd.txt
gmx rms -s md_0_1.tpr -f md_0_1.xtc -o rmsd.xvg < rmsd.txt
rm rmsd.txt
grace -hardcopy -hdevice SVG -nxy rmsd.xvg -printfile rmsd.svg

# Radius of Gyration (Rg, Proteína)
echo "1" > gyrate.txt
gmx gyrate -s md_0_1.tpr -f md_0_1.xtc -o gyrate.xvg < gyrate.txt
rm gyrate.txt
grace -hardcopy -hdevice SVG -nxy gyrate.xvg -printfile gyrate.svg

# RMSF (C-alpha)
echo "2" > rmsf.txt
gmx rmsf -s md_0_1.tpr -f md_0_1.xtc -o rmsf.xvg < rmsf.txt
rm rmsf.txt
grace -hardcopy -hdevice SVG -nxy rmsf.xvg -printfile rmsf.svg

# SASA (Protein)
echo "1" > sasa.txt
gmx sasa -s md_0_1.tpr -f md_0_1.xtc -o sasa.xvg < sasa.txt
rm sasa.txt
grace -hardcopy -hdevice SVG -nxy sasa.xvg -printfile sasa.svg

echo "Simulación y análisis completados. Revisa los archivos .xvg y .svg."