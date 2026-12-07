using BeninConnect.Shared.Application;
using BeninConnect.Modules.Editorial.Application.AdminEditorial;
using BeninConnect.Modules.Editorial.Application.Dtos;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Editorial.Application.Commands;

/// <summary>Publication écrite dans la console (brouillon, à valider comme les autres).</summary>
public sealed record CreateManualDraftCommand(string Content, IReadOnlyList<string>? Images = null) : ICommand<CandidateDto>, IValidatable
{
    public IEnumerable<(string, string)> Validate() => EditorialRules.Post(Content, Images);
}

/// <summary>Images null : celles du brouillon sont gardées.</summary>
public sealed record EditDraftCommand(Guid Id, string Content, IReadOnlyList<string>? Images = null) : ICommand<CandidateDto>, IValidatable
{
    public IEnumerable<(string, string)> Validate() => EditorialRules.Post(Content, Images);
}

/// <summary>Photo envoyée depuis la console (visuel dont BéninConnect détient les droits).</summary>
public sealed record UploadEditorialImageCommand(Stream Content, long Length) : ICommand<UploadedImageDto>;

/// <summary>Validation par un administrateur. ScheduledAt vide : dès que possible.</summary>
public sealed record ApproveCandidateCommand(Guid Id, string Content, DateTimeOffset? ScheduledAt, Guid? CommunityId, IReadOnlyList<string>? Images)
    : ICommand<CandidateDto>, IValidatable
{
    public IEnumerable<(string, string)> Validate() => EditorialRules.Post(Content, Images);
}

public sealed record RejectCandidateCommand(Guid Id, string? Reason) : ICommand<CandidateDto>;

public sealed record UnscheduleCandidateCommand(Guid Id) : ICommand<CandidateDto>;

public sealed record RetryCandidateCommand(Guid Id) : ICommand<CandidateDto>;

/// <summary>Étape lancée à la main depuis la console : collect, draft ou publish.</summary>
public sealed record RunEditorialStepCommand(string Step) : ICommand<PipelineReport>;

public sealed record AddSourceCommand(string Name, string Url) : ICommand<SourceDto>;

public sealed record UpdateSourceCommand(Guid Id, string Name, string Url, bool IsEnabled) : ICommand<SourceDto>;

public sealed record DeleteSourceCommand(Guid Id) : ICommand<CountDto>;
