using System.Security.Claims;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.IdentityModel.Tokens;

namespace BeninConnect.Modules.Identity.Api.Requests;

public sealed record EmailRequest(string Email);
