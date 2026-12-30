using Scalar.AspNetCore;
using VoltSight.Api.Extensions;
using VoltSight.Api.Middleware;
using VoltSight.Api.Services;
using VoltSight.Infrastructure;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers();
builder.Services.AddOpenApiWithBearer();
builder.Services.AddInfrastructure(builder.Configuration);
builder.Services.AddJwtAuthentication(builder.Configuration);
builder.Services.AddApiRateLimiting();
if (builder.Environment.IsDevelopment() && builder.Configuration.GetValue("MeterSimulator:AutoStart", true))
    builder.Services.AddHostedService<MeterSimulatorLauncher>();

var app = builder.Build();

app.UseMiddleware<ExceptionHandlingMiddleware>();

if (app.Environment.IsDevelopment())
{
    app.MapOpenApi().AllowAnonymous();
    app.MapScalarApiReference().AllowAnonymous(); // API test UI at /scalar
}
else
{
    app.UseHsts(); // NFR-03: browsers must use HTTPS
}

app.UseHttpsRedirection();
app.UseAuthentication();
app.UseAuthorization();
app.UseRateLimiter();
app.MapControllers();

app.Run();
