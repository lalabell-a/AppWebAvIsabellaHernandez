# Laboratorio IIB-02: REST con XML

Isabella Hernández. Se añade `WebApiPoliMusicRestXMLV4` a la solución `PoliMusicV4.sln`, conservando el backend SOAP y el frontend del laboratorio anterior.

## Ejecutar la solución completa

```powershell
powershell -ExecutionPolicy Bypass -File .\Scripts\Preparar.ps1
powershell -ExecutionPolicy Bypass -File .\Scripts\Iniciar.ps1
```

Las dependencias Web API se descargan de NuGet y no se versionan. La documentación del backend está en http://localhost:8097/Help.aspx; REST XML en http://localhost:8097/api/song; SOAP en http://localhost:8095/WebServiceSong.asmx y Song en http://localhost:8096/Song.aspx.

`ApiSongUrl` se define en WebAppPoliMusicV4/Web.config. `Models/SongModel.cs` conserva las propiedades del modelo backend y declara XmlType("Song") para mapear los elementos de ArrayOfSong. La página usa Async="true", PageAsyncTask, HttpClient con Accept application/xml y XmlSerializer. La tabla `gridViewSongRestXml` se agrega a los dos GridView SOAP.

La guía incluye un ejemplo que usa JsonConvert pese a pedir XML; aquí el contenido recibido y deserializado es XML real. POST devuelve el ID de OUTPUT INSERTED.ID_SONG, corrigiendo la confusión entre filas afectadas e identificador del ejemplo. Se usa la base aislada del laboratorio anterior, con sus cinco canciones. El README del backend describe contrato y preparación independiente.

## Verificar

```powershell
powershell -ExecutionPolicy Bypass -File .\Verificacion\ProbarREST.ps1
powershell -ExecutionPolicy Bypass -File .\Verificacion\ProbarSOAP.ps1
```

REST tiene 20 comprobaciones por HTTP e incluye creación temporal, lectura por ID, ID y Location, Plays nulo, actualización, eliminación y validaciones. La evidencia gráfica de Postman incluye GET 200 con XML y POST 201 con un ID real. El registro creado en Postman se eliminó después.

El entregable de este laboratorio es un ZIP únicamente de WebApiPoliMusicRestXMLV4, sin bin/obj/packages ni recursos multimedia, y la guía en PDF con tres capturas propias: API, Postman y frontend. Las capturas y los ZIP son entregables locales, no código para versionar.
