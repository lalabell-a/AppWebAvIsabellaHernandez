using System.Net;
using System.Web.Http;
using WebApiPoliMusicRestXMLV4.Models;
using WebApiPoliMusicRestXMLV4.Repositories;

namespace WebApiPoliMusicRestXMLV4.Controllers
{
    [RoutePrefix("api/song")]
    public class SongController : ApiController
    {
        private readonly SongRepository repository=new SongRepository();
        [HttpGet, Route(""), Route("~/api/songs")]
        public IHttpActionResult Get() { return Ok(repository.GetSongs()); }
        [HttpGet, Route("{id:int}",Name="GetSongById"), Route("~/api/songs/{id:int}")]
        public IHttpActionResult Get(int id)
        {
            var song=repository.GetSongById(id);
            return song==null?(IHttpActionResult)NotFound():Ok(song);
        }
        private bool Valid(Song song)
        {
            if(song==null) { ModelState.AddModelError("Song","El cuerpo XML Song es obligatorio."); return false; }
            if(song.Path!=null && song.Path.Contains("..")) ModelState.AddModelError("Path","No se permiten segmentos relativos.");
            return ModelState.IsValid;
        }
        [HttpPost, Route(""), Route("~/api/songs")]
        public IHttpActionResult Post([FromBody] Song song)
        {
            if(!Valid(song)) return BadRequest(ModelState);
            song.Id=repository.AddSong(song);
            return CreatedAtRoute("GetSongById",new { id=song.Id },song);
        }
        [HttpPut, Route("{id:int}"), Route("~/api/songs/{id:int}")]
        public IHttpActionResult Put(int id,[FromBody] Song song)
        {
            if(!Valid(song)) return BadRequest(ModelState);
            if(id!=song.Id || id<=0) return BadRequest("El ID de la URL debe coincidir con el ID del XML.");
            return repository.UpdateSong(song)>0?StatusCode(HttpStatusCode.NoContent):(IHttpActionResult)NotFound();
        }
        [HttpDelete, Route("{id:int}"), Route("~/api/songs/{id:int}")]
        public IHttpActionResult Delete(int id)
        {
            return repository.DeleteSong(id)>0?StatusCode(HttpStatusCode.NoContent):(IHttpActionResult)NotFound();
        }
    }
}
