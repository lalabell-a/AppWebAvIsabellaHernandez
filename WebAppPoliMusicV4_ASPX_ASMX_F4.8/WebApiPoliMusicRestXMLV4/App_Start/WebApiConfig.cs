using System.Web.Http;
namespace WebApiPoliMusicRestXMLV4
{
    public static class WebApiConfig
    {
        public static void Register(HttpConfiguration config)
        {
            config.MapHttpAttributeRoutes();
            config.Formatters.Remove(config.Formatters.JsonFormatter);
            config.Formatters.XmlFormatter.UseXmlSerializer=true;
            config.IncludeErrorDetailPolicy=IncludeErrorDetailPolicy.Never;
        }
    }
}
