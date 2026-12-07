using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Identity.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Identity.Contracts.Dtos;
using BeninConnect.Shared.Application.Common;

namespace BeninConnect.Modules.Identity.Application.Abstractions;

public static class UserMapping
{
    public static UserDto ToDto(this User u) => new(
        u.Id, u.FirstName, u.LastName, u.Email, u.Profession, u.Country, u.City, u.OriginCity, u.Bio,
        u.Interests.ToList(), u.AvatarColor, u.CoverImage, u.JoinedAt, u.IsEmailVerified, u.AvatarImage, u.IsOfficial);
}
