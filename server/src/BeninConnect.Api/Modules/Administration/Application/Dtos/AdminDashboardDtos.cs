using BeninConnect.Shared.Application;
using BeninConnect.Shared.Application.Dtos;

namespace BeninConnect.Modules.Administration.Application.Dtos;

public sealed record DailyPoint(DateOnly Day, int Count);

public sealed record AdminStatsDto(
    int Members, int NewMembers7Days, int NewMembers30Days, int VerifiedMembers, int SuspendedMembers,
    int Posts, int HiddenPosts, int Comments, int Communities, int PrivateCommunities,
    int UpcomingEvents, int EventParticipations, int Messages, int OpenReports,
    IReadOnlyList<DailyPoint> Signups, IReadOnlyList<DailyPoint> PostsPerDay,
    IReadOnlyList<LabelCount> TopCommunities, IReadOnlyList<LabelCount> MembersByCountry);
