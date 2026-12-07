using Microsoft.AspNetCore.Builder;

namespace BeninConnect.Modules.Administration.Contracts;

public static class AdminPolicies
{
    public const string Scheme = "Admin";

    public static string Policy(Permission permission) => $"admin:{permission}";

    /// <summary>Route de la console : jeton admin + rôle disposant de la permission.</summary>
    public static TBuilder RequirePermission<TBuilder>(this TBuilder builder, Permission permission) where TBuilder : IEndpointConventionBuilder =>
        builder.RequireAuthorization(Policy(permission));
}
