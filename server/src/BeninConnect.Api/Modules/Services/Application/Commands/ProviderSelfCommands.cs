using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Modules.Services.Domain.ValueObjects;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Commands;

public sealed record SaveMyProviderCommand(ProviderDetails Details, bool QualificationDeclared) : ICommand<MyProviderDto>;

/// <summary>Envoi en vérification (première publication ou après un refus).</summary>
public sealed record SubmitMyProviderCommand : ICommand<MyProviderDto>;

public sealed record SaveOfferingCommand(Guid? Id, OfferingDetails Details) : ICommand<OfferingDto>;

public sealed record DeleteOfferingCommand(Guid Id) : ICommand<CountDto>;

public sealed record UploadServiceImageCommand(Stream Content, long Length) : ICommand<UploadedImageDto>;

public sealed record UploadDocumentCommand(DocumentKind Kind, Stream Content, long Length, string? FileName) : ICommand<DocumentDto>;

public sealed record DeleteDocumentCommand(Guid Id) : ICommand<CountDto>;
