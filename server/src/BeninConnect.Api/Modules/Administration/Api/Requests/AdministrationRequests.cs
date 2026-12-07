using System.Security.Claims;
using System.Text;
using BeninConnect.Modules.Administration.Domain;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Mvc;
using Microsoft.IdentityModel.Tokens;
using BeninConnect.Modules.Administration.Domain.AdminUsers;

namespace BeninConnect.Modules.Administration.Api.Requests;

public sealed record PasswordRequest(string Password);

public sealed record AdminUpdateRequest(string DisplayName, AdminRole Role, bool IsActive);
