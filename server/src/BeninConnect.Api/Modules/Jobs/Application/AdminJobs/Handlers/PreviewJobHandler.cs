using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Jobs.Application;

public sealed class PreviewJobHandler(IJobsDb db) : IRequestHandler<PreviewJobQuery, JobOfferDto>
{
    public async Task<JobOfferDto> Handle(PreviewJobQuery request, CancellationToken ct) =>
        JobQueries.Detail(await JobQueries.FindReadableAsync(db.Offers, request.Id, ct), false, false);
}
