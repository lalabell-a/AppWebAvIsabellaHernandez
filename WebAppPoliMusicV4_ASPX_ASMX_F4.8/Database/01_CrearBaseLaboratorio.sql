-- Base aislada: no elimina ni modifica BDD_PoliMusic ni laboratorios previos.
IF DB_ID(N'BDD_PoliMusic_LabSOAP') IS NULL CREATE DATABASE BDD_PoliMusic_LabSOAP;
GO
USE BDD_PoliMusic_LabSOAP;
GO
IF OBJECT_ID(N'dbo.TBL_SONG', N'U') IS NULL
BEGIN
 CREATE TABLE dbo.TBL_SONG (ID_SONG int IDENTITY(1,1) NOT NULL CONSTRAINT PK_TBL_SONG PRIMARY KEY, SONG_NAME varchar(50) NOT NULL, SONG_PATH varchar(255) NOT NULL, PLAYS int NULL CONSTRAINT DF_TBL_SONG_PLAYS DEFAULT(0));
END;
GO
-- Audios distintos de ejemplo, descargados por Scripts/DescargarCanciones.ps1.
-- SoundHelix Song 1-4 by T. Schuerger (soundhelix.com).
INSERT INTO dbo.TBL_SONG(SONG_NAME, SONG_PATH, PLAYS)
SELECT seed.SONG_NAME, seed.SONG_PATH, 0
FROM (VALUES
 ('SoundHelix Song 1', '~/SongFiles/soundhelix-song-1.mp3'),
 ('SoundHelix Song 2', '~/SongFiles/soundhelix-song-2.mp3'),
 ('SoundHelix Song 3', '~/SongFiles/soundhelix-song-3.mp3'),
 ('SoundHelix Song 4', '~/SongFiles/soundhelix-song-4.mp3')
) AS seed(SONG_NAME, SONG_PATH)
WHERE NOT EXISTS (SELECT 1 FROM dbo.TBL_SONG existing WHERE existing.SONG_PATH=seed.SONG_PATH);
GO
USE BDD_PoliMusic_LabSOAP;
GO
IF NOT EXISTS(SELECT 1 FROM dbo.TBL_SONG WHERE SONG_PATH='~/SongFiles/bensound-adventure.mp3')
 INSERT INTO dbo.TBL_SONG(SONG_NAME,SONG_PATH,PLAYS) VALUES ('Adventure','~/SongFiles/bensound-adventure.mp3',0);
GO
