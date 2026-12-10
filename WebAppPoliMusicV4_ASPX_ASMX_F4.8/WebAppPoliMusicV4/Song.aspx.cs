using System;
using System.Configuration;
using System.Collections.Generic;
using System.IO;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Threading.Tasks;
using System.Xml;
using System.Xml.Serialization;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
namespace WebAppPoliMusicV4 {
 public partial class Song : Page {
  protected Literal litCount;
  protected Label lblStatus;
  protected Label lblRestStatus;
  protected GridView gridViewSongRestXml;
  protected GridView gridViewSong,gridViewSong1;
  protected Button btnRefresh;
  protected void Page_Load(object sender,EventArgs e) { if(!IsPostBack) LoadAll(); }
  protected void Refresh_Click(object sender,EventArgs e) { LoadAll(); }
  private void LoadAll() { BindData(); RegisterAsyncTask(new PageAsyncTask(LoadSongsRestXml)); }
  private async Task LoadSongsRestXml()
  {
   try
   {
    using(var client=new HttpClient(new HttpClientHandler { UseProxy=false }))
    {
     client.Timeout=TimeSpan.FromSeconds(15);
     client.DefaultRequestHeaders.Accept.Add(new MediaTypeWithQualityHeaderValue("application/xml"));
     using(var response=await client.GetAsync(ConfigurationManager.AppSettings["ApiSongUrl"]))
     {
      response.EnsureSuccessStatusCode();
      if(response.Content.Headers.ContentType?.MediaType!="application/xml") throw new InvalidOperationException("La respuesta no es XML.");
      string xml=await response.Content.ReadAsStringAsync();
      var serializer=new XmlSerializer(typeof(List<Models.SongModel>),new XmlRootAttribute("ArrayOfSong"));
      using(var text=new StringReader(xml))
      using(var reader=XmlReader.Create(text,new XmlReaderSettings { DtdProcessing=DtdProcessing.Prohibit, XmlResolver=null }))
      {
       var songs=(List<Models.SongModel>)serializer.Deserialize(reader);
       gridViewSongRestXml.DataSource=songs; gridViewSongRestXml.DataBind();
       lblRestStatus.Text="● Conexión REST + XML exitosa · GET /api/song · " + songs.Count + " canciones · HTTP " + (int)response.StatusCode;
      }
     }
    }
   }
   catch(Exception ex) when(ex is HttpRequestException || ex is TaskCanceledException || ex is InvalidOperationException || ex is XmlException)
   {
    Trace.Warn("REST XML","No se pudo consultar la Web API.",ex);
    gridViewSongRestXml.DataSource=null; gridViewSongRestXml.DataBind();
    lblRestStatus.Text="No se pudo consultar la Web API REST + XML. Inicia el backend REST y actualiza.";
   }
  }
  private void BindData() {
   try {
    using(var service=new ServiceReferenceSong.WebServiceSong()) {
     service.Url=ConfigurationManager.AppSettings["SongServiceUrl"]; service.Timeout=15000;
     var songs=service.Read(); var ds=service.ReadDataSet();
     gridViewSong.DataSource=songs; gridViewSong.DataBind();
     gridViewSong1.DataSource=ds.Tables["TBL_SONG"]; gridViewSong1.DataBind();
     litCount.Text=ds.Tables["TBL_SONG"].Rows.Count.ToString();
     lblStatus.Text="● Conexión SOAP exitosa · Read() + ReadDataSet() · " + DateTime.Now.ToString("HH:mm:ss");
    }
   } catch(Exception ex) when(ex is System.Net.WebException || ex is System.Web.Services.Protocols.SoapException || ex is InvalidOperationException) {
    Trace.Warn("SOAP","No se pudo consultar el servicio.",ex);
    gridViewSong.DataSource=null; gridViewSong.DataBind(); gridViewSong1.DataSource=null; gridViewSong1.DataBind(); litCount.Text="0";
    lblStatus.Text="No se pudo conectar al servicio SOAP. Inicia el backend y actualiza la biblioteca.";
   }
  }
  protected string AudioPath(object value) {
   string p=Convert.ToString(value);
   if(!p.StartsWith("~/SongFiles/",StringComparison.OrdinalIgnoreCase)||p.Contains("..")) return "";
   return HttpUtility.HtmlAttributeEncode(ResolveUrl(p));
  }
 }
}
