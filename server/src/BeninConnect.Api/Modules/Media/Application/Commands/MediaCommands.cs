using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Media.Application;

/// <summary>Content doit permettre la lecture répétée (Seek) : la signature est lue avant l'enregistrement.</summary>
public sealed record StoreImageCommand(Stream Content, long Length) : ICommand<MediaResponse>;

/// <summary>Vidéo d'une publication (60 Mo). Content doit permettre la lecture répétée (Seek).</summary>
public sealed record StoreVideoCommand(Stream Content, long Length) : ICommand<MediaResponse>;
