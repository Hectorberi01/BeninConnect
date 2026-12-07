namespace BeninConnect.Modules.Administration.Application;

/// <summary>Dimensions d'une image lues dans son en-tête (implémentée dans Infrastructure).</summary>
public interface IImageSizeReader
{
    /// <summary>JPEG, PNG ou WebP ; null : format non reconnu.</summary>
    (int Width, int Height)? Read(ReadOnlySpan<byte> data);
}
