using System.ComponentModel.DataAnnotations;
using System.Xml.Serialization;

namespace WebApiPoliMusicRestXMLV4.Models
{
    [XmlRoot("Song")]
    public class Song
    {
        public int Id { get; set; }
        [Required, StringLength(50)]
        public string Name { get; set; }
        [Required, StringLength(255)]
        [RegularExpression(@"^~/SongFiles/[^\\<>""\r\n]+\.(mp3|wav|ogg)$", ErrorMessage="Usa una ruta de audio dentro de ~/SongFiles/.")]
        public string Path { get; set; }
        [Range(0, int.MaxValue)]
        public int? Plays { get; set; }
    }
}
