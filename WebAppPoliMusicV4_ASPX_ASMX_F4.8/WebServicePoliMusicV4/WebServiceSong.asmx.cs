using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.Services;
using System.Web.Services.Protocols;
using WebServicePoliMusicV4.Entities;
namespace WebServicePoliMusicV4 {
 [WebService(Namespace="http://tempuri.org/", Description="PoliMusic V4 · CRUD de canciones SOAP + XML")]
 [WebServiceBinding(ConformsTo=WsiProfiles.BasicProfile1_1)]
 public class WebServiceSong : WebService {
  private static SqlConnection Connection() { return new SqlConnection(ConfigurationManager.ConnectionStrings["BDD_PoliMusicConnectionString"].ConnectionString); }
  private static void Validate(int id) { if(id <= 0) throw new SoapException("El identificador debe ser mayor que cero.", SoapException.ClientFaultCode); }
  private static void Validate(string name,string path) {
   if(string.IsNullOrWhiteSpace(name)||name.Length>50||string.IsNullOrWhiteSpace(path)||path.Length>255)
    throw new SoapException("Nombre (1 a 50 caracteres) y ruta (1 a 255 caracteres) son obligatorios.",SoapException.ClientFaultCode);
   if(!(path.StartsWith("~/SongFiles/",StringComparison.OrdinalIgnoreCase))||path.Contains("..")||path.Contains("\\")||path.Contains("\"")||path.Contains("<"))
    throw new SoapException("La ruta debe pertenecer a ~/SongFiles/ y no contener segmentos relativos.",SoapException.ClientFaultCode);
  }
  [WebMethod(Description="Lista las canciones como DataSet con esquema XML.")]
  public DataSet ReadDataSet() {
   using(var conn=Connection()) using(var cmd=new SqlCommand("SELECT ID_SONG, SONG_NAME, SONG_PATH, PLAYS FROM dbo.TBL_SONG ORDER BY ID_SONG",conn)) using(var adapter=new SqlDataAdapter(cmd)) {
    var ds=new DataSet("PoliMusic"); adapter.Fill(ds,"TBL_SONG"); return ds;
   }
  }
  [WebMethod(Description="Lista las canciones como entidades Song; admite PLAYS nulo.")]
  public List<Song> Read() {
   var songs=new List<Song>();
   using(var conn=Connection()) using(var cmd=new SqlCommand("SELECT ID_SONG, SONG_NAME, SONG_PATH, PLAYS FROM dbo.TBL_SONG ORDER BY ID_SONG",conn)) {
    conn.Open(); using(var reader=cmd.ExecuteReader()) while(reader.Read()) songs.Add(new Song { Id=reader.GetInt32(0),Name=reader.GetString(1),Path=reader.GetString(2),Plays=reader.IsDBNull(3)?(int?)null:reader.GetInt32(3) });
   } return songs;
  }
  [WebMethod(Description="Crea una canción y devuelve el número de filas insertadas.")]
  public int Create(string name,string path) {
   Validate(name,path); return Execute("INSERT INTO dbo.TBL_SONG (SONG_NAME, SONG_PATH, PLAYS) VALUES (@name,@path,0)",0,name,path);
  }
  [WebMethod(Description="Actualiza una canción; devuelve 1 si existe o 0 si no existe.")]
  public int Update(int idSong,string name,string path) {
   Validate(idSong); Validate(name,path); return Execute("UPDATE dbo.TBL_SONG SET SONG_NAME=@name, SONG_PATH=@path WHERE ID_SONG=@id",idSong,name,path);
  }
  [WebMethod(Description="Elimina una canción; devuelve el número de filas eliminadas.")]
  public int Delete(int idSong) { Validate(idSong); return Execute("DELETE FROM dbo.TBL_SONG WHERE ID_SONG=@id",idSong,null,null); }
  private static int Execute(string sql,int id,string name,string path) {
   using(var conn=Connection()) using(var cmd=new SqlCommand(sql,conn)) {
    cmd.Parameters.Add("@id",SqlDbType.Int).Value=id;
    if(name!=null) { cmd.Parameters.Add("@name",SqlDbType.VarChar,50).Value=name.Trim(); cmd.Parameters.Add("@path",SqlDbType.VarChar,255).Value=path.Trim(); }
    conn.Open(); return cmd.ExecuteNonQuery();
   }
  }
 }
}
