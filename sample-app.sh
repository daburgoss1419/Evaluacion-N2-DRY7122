#!/bin/bash

# Limpieza preventiva interna para el pipeline de Jenkins
docker stop samplerunning || true
docker rm samplerunning || true

# Creación de estructura temporal
rm -rf tempdir
mkdir tempdir
mkdir tempdir/templates
mkdir tempdir/static

# Copia de recursos de la app
cp sample_app.py tempdir/.
cp -r templates/* tempdir/templates/.
cp -r static/* tempdir/static/.

# Construcción dinámica del Dockerfile (Ojo: todo en minúscula "Dockerfile")
echo "FROM python:3.9" >> tempdir/Dockerfile
echo "RUN pip install flask" >> tempdir/Dockerfile
echo "COPY ./static /home/myapp/static/ " >> tempdir/Dockerfile
echo "COPY ./templates /home/myapp/templates/ " >> tempdir/Dockerfile
echo "COPY sample_app.py /home/myapp/" >> tempdir/Dockerfile
echo "EXPOSE 8888" >> tempdir/Dockerfile
echo "CMD python3 /home/myapp/sample_app.py" >> tempdir/Dockerfile

# Compilación e inicio del contenedor de producción en puerto 8888
cd tempdir
docker build -t sampleapp .
docker run -t -d -p 8888:8888 --name samplerunning sampleapp
docker ps -a
