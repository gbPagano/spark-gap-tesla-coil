



# Bobina de Tesla com centelhador rotativo

A bobina de Tesla com centelhador rotativo (*rotary spark-gap Tesla coil*) foi modelada, construída e testada em um TCC de Engenharia Elétrica na Universidade Federal de Uberlândia (UFU). O trabalho compara as frequências previstas pelo modelo de circuitos ressonantes acoplados com as medições de bancada.

[Leia o TCC publicado no Repositório Institucional da UFU](https://repositorio.ufu.br/entities/publication/543cd77e-b4d6-47f8-a950-a50de2413356).

## Vídeo do protótipo em operação

https://github.com/user-attachments/assets/3a326a06-a130-4aa3-a4d4-bed4d8adb172

## Montagem no FreeCAD

<img src="tcc/assets/fotos/montagem-freecad.jpg" alt="Modelo 3D da bobina de Tesla, com o terminal toroidal no topo e os componentes distribuídos em plataformas na base" width="320">

[Arquivo da montagem (`assembly.FCStd`)](freecad/assembly.FCStd)

## Arquivos do projeto

- [Monografia](tcc/main.typ) em Typst, com o modelo, os métodos de ensaio e a discussão dos resultados.
- [Vídeo da apresentação do TCC no YouTube](https://youtu.be/miuWAcqxqMs?si=N8BB_Ox4BVkpkGZM).
- [Slides da defesa](tcc/defesa.html) em HTML. Abra o arquivo no navegador a partir de uma cópia local do repositório.
- [Projeto mecânico](freecad/): montagem e modelos das peças em FreeCAD.
- [Banco de capacitores (MMC)](mmc/): esquemático e placa no KiCad, com os registros de medição.
- [Simulador em Rust](simulador-rs/), com comparação numérica com o ngspice.
- [Enroladora do secundário](coil-winding/): projeto mecânico, firmware para ESP32-S3 e painel de acompanhamento.

O repositório usa Git LFS para os arquivos de mídia e CAD. Se a cópia local só tiver os ponteiros, execute `git lfs pull` para baixar os arquivos.
