using System;
using System.Configuration;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
namespace WebAppPoliMusicV4 {
 public partial class Song : Page {
  protected Literal litCount;
  protected Label lblStatus;
  protected GridView gridViewSong,gridViewSong1;
  protected Button btnRefresh;
  protected void Page_Load(object sender,EventArgs e) { if(!IsPostBack) BindData(); }
  protected void Refresh_Click(object sender,EventArgs e) { BindData(); }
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