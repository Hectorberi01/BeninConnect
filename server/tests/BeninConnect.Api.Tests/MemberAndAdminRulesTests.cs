using BeninConnect.Modules.Administration.Domain;
using BeninConnect.Modules.Identity.Domain;
using BeninConnect.Shared.Domain;
using BeninConnect.Modules.Administration.Domain.AdminUsers;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Api.Tests;

/// <summary>Règles portées par UserBlock (Identity) et AdminUser (Administration), sans base de données.</summary>
public sealed class MemberAndAdminRulesTests
{
    private static readonly DateTimeOffset Now = new(2026, 12, 3, 12, 0, 0, TimeSpan.Zero);

    [Fact]
    public void A_member_cannot_block_themselves()
    {
        var me = Guid.NewGuid();
        Assert.Throws<DomainException>(() => UserBlock.Create(me, me, Now));
        Assert.Equal(me, UserBlock.Create(me, Guid.NewGuid(), Now).BlockerId);
    }

    [Fact]
    public void An_admin_changes_neither_their_own_role_nor_their_activation()
    {
        var me = AdminUser.Create(Guid.NewGuid(), "admin@exemple.test", "Admin", "hash", AdminRole.SuperAdmin, Now);
        Assert.Throws<DomainException>(() => me.Update(me.Id, "Admin", AdminRole.Moderator, true));
        Assert.Throws<DomainException>(() => me.Update(me.Id, "Admin", AdminRole.SuperAdmin, false));

        me.Update(me.Id, "Nouveau nom", AdminRole.SuperAdmin, true);
        Assert.Equal("Nouveau nom", me.DisplayName);

        me.Update(Guid.NewGuid(), "Nouveau nom", AdminRole.Moderator, true);
        Assert.Equal(AdminRole.Moderator, me.Role);
    }

    [Fact]
    public void Losing_an_active_super_admin_is_detected()
    {
        var super = AdminUser.Create(Guid.NewGuid(), "super@exemple.test", "Super", "hash", AdminRole.SuperAdmin, Now);
        Assert.True(super.LosesActiveSuperAdmin(AdminRole.Moderator, true));
        Assert.True(super.LosesActiveSuperAdmin(AdminRole.SuperAdmin, false));
        Assert.False(super.LosesActiveSuperAdmin(AdminRole.SuperAdmin, true));

        var moderator = AdminUser.Create(Guid.NewGuid(), "modo@exemple.test", "Modo", "hash", AdminRole.Moderator, Now);
        Assert.False(moderator.LosesActiveSuperAdmin(AdminRole.Moderator, false));
    }
}
