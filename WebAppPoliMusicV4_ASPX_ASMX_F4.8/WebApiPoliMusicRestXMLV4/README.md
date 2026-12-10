# PoliMusic REST + XML

Isabella Hernández. Laboratorio IIB-02, Aplicaciones Web Avanzadas.

ASP.NET Web API 2 sobre .NET Framework 4.8. Modelo `Song`, controlador `SongController` y repositorio `SongRepository` con SQL parametrizado ADO.NET, sin ORM.

## Preparación

Se necesita Windows, Visual Studio con ASP.NET y .NET Framework 4.8 Developer Pack, IIS Express y SQL Server Express LocalDB. Desde esta carpeta:

```powershell
powershell -ExecutionPolicy Bypass -File .\Preparar.ps1
```

Restaura dependencias oficiales de NuGet, crea de forma idempotente la base aislada `BDD_PoliMusic_LabSOAP` y compila. No elimina ni altera otras bases. Se usa la misma base que el laboratorio SOAP para que ambos backends devuelvan las mismas cinco canciones. La cadena puede cambiarse en Web.config si se necesita la instancia SQL Server de clase.

Abrir el csproj en Visual Studio y ejecutar con IIS Express en http://localhost:8097/. La opción **API** abre Help.aspx. La documentación enumera los endpoints reales desde ApiExplorer. Al integrar con el repositorio anterior, `Scripts/Iniciar.ps1` levanta SOAP en 8095, frontend en 8096 y REST en 8097.

## Contrato XML

Cabeceras: `Accept: application/xml` y, para POST/PUT, `Content-Type: application/xml`. JSON se desactiva para cumplir el objetivo XML de la guía. Alias `/api/songs` disponible por la diferencia entre plural y singular en el documento.

| Método | Recurso | Respuesta |
|---|---|---|
| GET | /api/song | 200, ArrayOfSong |
| GET | /api/song/{id} | 200, Song; 404 si no existe |
| POST | /api/song | 201, Song con ID real y Location |
| PUT | /api/song/{id} | 204; 400 si ID no coincide; 404 si no existe |
| DELETE | /api/song/{id} | 204; 404 si no existe |

```xml
<Song>
  <Name>Canción de prueba</Name>
  <Path>~/SongFiles/bensound-adventure.mp3</Path>
  <Plays>0</Plays>
</Song>
```

PUT incluye además `<Id>` con el ID de la URL. Plays admite nulo usando `xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"` y `<Plays xsi:nil="true"/>`. Nombre y ruta son obligatorios; sus límites son 50 y 255 caracteres. Se rechazan rutas relativas, XML malformado y valores negativos de Plays. POST usa OUTPUT INSERTED.ID_SONG, corrigiendo el ejemplo de la guía que confundía filas afectadas con ID.

## Pruebas y entrega

En el repositorio completo, `Verificacion/ProbarREST.ps1` comprueba CRUD, XML, nulos, errores HTTP y el tercer GridView del frontend. También se hicieron consultas GET y una creación POST reales en Postman, conservando las capturas en el PDF entregado. La canción de prueba se eliminó después de la captura.

El ZIP académico incluye únicamente este proyecto y sus scripts de preparación. Excluye bin, obj, packages, SongFiles, PlaylistImages y UserImages. El backend no sirve los audios: el frontend mantiene esos recursos y los dos backends consultan la tabla común.

Este proyecto está preparado para uso académico local; sus endpoints no implementan autenticación.
