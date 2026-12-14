using Microsoft.EntityFrameworkCore;
using VoltSight.Core.Entities;
using VoltSight.Core.Repositories;
using VoltSight.Infrastructure.Data;
using VoltSight.Infrastructure.Repositories.Base;

namespace VoltSight.Infrastructure.Repositories;

public class UserRepository(VoltSightDbContext db) : Repository<AppUser>(db), IUserRepository
{
    public Task<AppUser?> GetByEmailAsync(string email, CancellationToken ct = default) =>
        Set.FirstOrDefaultAsync(u => u.Email == email.Trim().ToLower(), ct);

    public Task<bool> EmailExistsAsync(string email, CancellationToken ct = default) =>
        Set.AnyAsync(u => u.Email == email.Trim().ToLower(), ct);
}
