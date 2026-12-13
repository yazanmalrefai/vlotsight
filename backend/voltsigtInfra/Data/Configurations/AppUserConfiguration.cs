using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Data.Configurations;

public class AppUserConfiguration : IEntityTypeConfiguration<AppUser>
{
    public void Configure(EntityTypeBuilder<AppUser> b)
    {
        b.ToTable("app_user");
        b.HasKey(x => x.UserId);
        b.Property(x => x.UserId).UseIdentityAlwaysColumn();
        b.HasIndex(x => x.Email).IsUnique();
        b.Property(x => x.FullName).HasMaxLength(150);
        b.Property(x => x.Email).HasMaxLength(255);
        b.Property(x => x.Mobile).HasMaxLength(20);
        b.Property(x => x.Role).HasMaxLength(20);
        b.Property(x => x.Language).HasMaxLength(2);
    }
}
