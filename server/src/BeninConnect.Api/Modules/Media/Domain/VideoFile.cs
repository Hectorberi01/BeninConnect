namespace BeninConnect.Modules.Media.Domain;

/// <summary>Vidéo d'une publication (compressée par l'application : 720p, 60 s) ; MP4 ou MOV.</summary>
public static class VideoFile
{
    public const long MaxBytes = 60 * 1024 * 1024;
}
