# Laboratorio 05 · WebService SOAP + XML

**Estudiante: Isabella Hernández** · Aplicaciones Web Avanzadas

Implementación del documento `LabWebAv-IIB-01-WebService-SOAP-XML.docx`, sobre el repositorio `lalabell-a/AppWebAvIsabellaHernandez`, revisión base `aff33ac`. Se conserva el diseño de `Lab04_WebAppNTier/WebAppPoliMusicV3` y se copian sus recursos. La nueva versión está separada de V3.

## Proyectos

- `WebServicePoliMusicV4`: ASP.NET ASMX, .NET Framework 4.8, ADO.NET y SQL Server. `Entities/Song.cs` contiene Id, Name, Path y Plays nullable. `WebServiceSong.asmx` publica Read, ReadDataSet, Create, Update y Delete.
- `WebAppPoliMusicV4`: ASP.NET Web Forms 4.8. `Site.Master` muestra PoliMusicIsabellaHernandez y la opción Song. `Song.aspx` consume exclusivamente el proxy SOAP `ServiceReferenceSong/Reference.cs`, generado desde el WSDL del backend con la herramienta oficial `wsdl.exe`. No tiene referencia al ensamblado backend ni conexión SQL. El proxy heredado de `SoapHttpClientProtocol` es una referencia web ASMX válida equivalente al consumidor WCF sugerido en la guía.
- El GridView `gridViewSong` muestra entidades recibidas por Read dentro de «Ver entidades recibidas». `gridViewSong1` muestra ReadDataSet y permite reproducir audio HTML5.

Flujo: navegador → Song.aspx → proxy SOAP/HTTP/XML → WebServiceSong.asmx → SQL Server → XML → GridView.

## Ejecutar

Requisitos: Windows, Visual Studio con «Desarrollo de ASP.NET y web», .NET Framework 4.8 Developer Pack, IIS Express y SQL Server Express LocalDB. No se necesitan paquetes NuGet.

Desde PowerShell, ubicado en esta carpeta:

```powershell
powershell -ExecutionPolicy Bypass -File .\Scripts\Preparar.ps1
powershell -ExecutionPolicy Bypass -File .\Scripts\Iniciar.ps1
```

1. Abrir http://localhost:8095/WebServiceSong.asmx y su definición http://localhost:8095/WebServiceSong.asmx?WSDL.
2. Abrir http://localhost:8096/Song.aspx. El mensaje «Conexión SOAP exitosa» solo aparece después de completar Read y ReadDataSet.
3. Reproducir Adventure. Desplegar «Ver entidades recibidas» para ver el primer GridView.
4. Detener las instancias iniciadas por el script con `powershell -ExecutionPolicy Bypass -File .\Scripts\Detener.ps1`.

También se puede abrir `PoliMusicV4.sln` en Visual Studio, compilar y configurar ambos proyectos como proyectos de inicio. Sus URL están configuradas en 8095 y 8096. Si se cambian los puertos, actualizar SongServiceUrl en el Web.config del frontend y los enlaces del WSDL.

## Base de datos

Se usa `BDD_PoliMusic_LabSOAP` en `(LocalDB)\MSSQLLocalDB`, autenticación integrada de Windows. El esquema de TBL_SONG conserva las columnas del SQL original: ID_SONG int identity PK, SONG_NAME varchar(50), SONG_PATH varchar(255), PLAYS int nullable. El script idempotente `Database/01_CrearBaseLaboratorio.sql` crea solo la tabla necesaria y una canción con archivo disponible. No ejecuta el DROP DATABASE del SQL descargado y no cambia las bases anteriores. Para usar la BDD_PoliMusic de clase, cambiar la cadena de conexión del backend y comprobar que esas columnas existen.

El método Create devuelve filas afectadas, como exige la guía. Update y Delete devuelven 0 para un ID inexistente. Las consultas usan parámetros SQL tipados; Read admite PLAYS nulo; entradas inválidas producen SOAP Fault. Las rutas de audio se limitan a SongFiles. Este es un entorno académico local sin autenticación de servicios.

## Recursos y ZIP académico

Se copiaron SongFiles, PlaylistImages y UserImages desde V3 en la versión local. La biblioteca incluye Adventure y cuatro canciones diferentes de ejemplo: SoundHelix Song 1, 2, 3 y 4, de T. Schürger (soundhelix.com). Los audios originales se obtienen de https://www.soundhelix.com/audio-examples y se acreditan también en la página Song.

`Scripts/DescargarCanciones.ps1` descarga los cuatro MP3 de SoundHelix. `Preparar.ps1` lo ejecuta antes de crear los registros. Los registros se insertan solo si su ruta no existe, por lo que preparar de nuevo no duplica canciones. Se necesita Internet para recuperar estos audios al extraer el ZIP; la reproducción posterior usa archivos locales.

El ZIP de entrega excluye `bin`, `obj`, `SongFiles`, `PlaylistImages`, `UserImages`, `.runtime`, `.vs` y archivos temporales. Después de extraerlo, ejecutar Preparar.ps1 dentro del mismo repositorio permite recuperar esas carpetas desde V3. Si se extrae por separado, copiarlas manualmente de la versión anterior a WebAppPoliMusicV4 antes de probar el reproductor.

## Pruebas y evidencia

```powershell
powershell -ExecutionPolicy Bypass -File .\Verificacion\ProbarSOAP.ps1
```

Las pruebas envían sobres SOAP reales por HTTP. Verifican WSDL, esquema XML del DataSet, coincidencia de lecturas, Create, Read, Update con apóstrofe, Delete, ID inexistente, SOAP Fault, consumo desde ASPX, nombre de estudiante y disponibilidad HTTP del audio. Solo crean y eliminan una canción temporal en la base aislada. `Evidencias/Resultado-pruebas.txt` registra el resultado real y los XML guardan solicitudes y respuestas.

`Evidencias/Song-IsabellaHernandez.png` es una captura real del frontend durante la reproducción, con ambos GridView desplegados y la conexión SOAP exitosa. El JPG original se conserva junto al PNG.

## SoapUI Open Source

`SoapUI/PoliMusic-SOAP-soapui-project.xml` contiene un proyecto importable con el contrato WSDL y solicitudes de los cinco métodos. En SoapUI: File → Import Project, elegir ese XML; abrir Read y enviar. Endpoint: http://localhost:8095/WebServiceSong.asmx. Para Update/Delete, reemplazar idSong por el ID real de una canción de prueba. Create/Update/Delete modifican datos: usar la base aislada. Las pruebas automatizadas incluidas se ejecutaron por HTTP; no se afirma una ejecución gráfica de SoapUI.

## Entrega y GitHub

Entregar el ZIP del código y el PNG de Song en la plataforma del curso. Los audios, las capturas y los resultados generados permanecen locales y están excluidos del control de versiones. Los scripts permiten preparar los recursos y repetir las pruebas.
