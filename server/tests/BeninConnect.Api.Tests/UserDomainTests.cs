using BeninConnect.Modules.Identity.Domain;
using BeninConnect.Shared.Domain;
using BeninConnect.Modules.Identity.Domain.Events;
using BeninConnect.Shared.Domain.DomainErrors;
using BeninConnect.Shared.Domain.DomainEvents;

namespace BeninConnect.Api.Tests;

/// <summary>Règles du compte membre (sans base de données) : vérification d'email, réinitialisation du mot de passe, suspension, profil.</summary>
public sealed class UserDomainTests
{
    private static readonly DateTimeOffset Now = new(2026, 12, 3, 10, 0, 0, TimeSpan.Zero);

    private static User NewMember(string code = "123456") =>
        User.Register(Guid.NewGuid(), " Afi ", " Kpodo ", " Afi.Kpodo@Exemple.TEST ", "hash-initial", "Bénin", "Cotonou", Now, "#087F5B", code);

    private static User VerifiedMember()
    {
        var user = NewMember();
        user.VerifyEmail("123456");
        return user;
    }

    [Fact]
    public void Registration_normalizes_identity_and_waits_for_verification()
    {
        var user = NewMember();

        Assert.Equal("afi.kpodo@exemple.test", user.Email);
        Assert.Equal("Afi Kpodo", user.DisplayName);
        Assert.False(user.IsEmailVerified);
        Assert.Equal("123456", user.VerificationCode);
    }

    [Fact]
    public void The_right_code_verifies_the_email_once()
    {
        var user = NewMember();

        user.VerifyEmail(" 123456 ");

        Assert.True(user.IsEmailVerified);
        Assert.Null(user.VerificationCode);
        Assert.Equal(new IDomainEvent[] { new EmailVerified(user.Id) }, user.PullDomainEvents());
        Assert.False(user.HasDomainEvents()); // retirés une fois lus
    }

    [Fact]
    public void A_wrong_code_is_rejected()
    {
        var user = NewMember();

        Assert.Throws<DomainException>(() => user.VerifyEmail("000000"));
        Assert.False(user.IsEmailVerified);
    }

    /// <summary>Sans ce refus, verify-email délivrerait un jeton pour n'importe quel compte vérifié.</summary>
    [Fact]
    public void A_verified_account_cannot_be_verified_again_even_with_its_old_code()
    {
        var user = VerifiedMember();

        Assert.Throws<DomainException>(() => user.VerifyEmail("123456"));
        Assert.Throws<DomainException>(() => user.VerifyEmail("000000"));
    }

    [Fact]
    public void The_official_account_cannot_be_verified()
    {
        var official = User.CreateOfficial(Guid.NewGuid(), "BéninConnect", "officiel@exemple.test", "hash", "Compte officiel", Now);

        Assert.Throws<DomainException>(() => official.VerifyEmail("000000"));
    }

    [Fact]
    public void A_renewed_code_replaces_the_previous_one_until_verification()
    {
        var user = NewMember();
        user.RenewVerificationCode("654321");

        Assert.Throws<DomainException>(() => user.VerifyEmail("123456"));
        user.VerifyEmail("654321");

        user.RenewVerificationCode("111111"); // déjà vérifié : ignoré
        Assert.Null(user.VerificationCode);
    }

    [Fact]
    public void Password_reset_with_the_right_code_changes_the_password_once()
    {
        var user = NewMember();
        user.RequestPasswordReset("654321", Now.AddMinutes(30));

        user.ResetPassword(" 654321 ", "hash-nouveau", Now.AddMinutes(5));

        Assert.Equal("hash-nouveau", user.PasswordHash);
        Assert.True(user.IsEmailVerified); // le code a été reçu par email
        Assert.Null(user.VerificationCode);
        Assert.Null(user.PasswordResetCode);
        Assert.Throws<DomainException>(() => user.ResetPassword("654321", "hash-autre", Now.AddMinutes(6)));
        Assert.Equal("hash-nouveau", user.PasswordHash);
    }

    [Fact]
    public void An_expired_reset_code_is_rejected_and_cleared()
    {
        var user = VerifiedMember();
        user.RequestPasswordReset("654321", Now.AddMinutes(30));

        Assert.Throws<DomainException>(() => user.ResetPassword("654321", "hash-nouveau", Now.AddMinutes(31)));

        Assert.Equal("hash-initial", user.PasswordHash);
        Assert.Null(user.PasswordResetCode);
        Assert.Null(user.PasswordResetExpiresAt);
    }

    [Fact]
    public void Reset_code_is_blocked_after_five_wrong_attempts()
    {
        var user = VerifiedMember();
        user.RequestPasswordReset("654321", Now.AddMinutes(30));

        for (var i = 0; i < User.MaxResetAttempts; i++)
        {
            Assert.Throws<DomainException>(() => user.ResetPassword("000000", "hash-pirate", Now));
        }

        Assert.Throws<DomainException>(() => user.ResetPassword("654321", "hash-nouveau", Now)); // même le bon code
        Assert.Equal("hash-initial", user.PasswordHash);
        Assert.Null(user.PasswordResetCode);
    }

    [Fact]
    public void A_new_reset_request_restarts_the_attempt_count()
    {
        var user = VerifiedMember();
        user.RequestPasswordReset("654321", Now.AddMinutes(30));
        Assert.Throws<DomainException>(() => user.ResetPassword("000000", "hash-pirate", Now));

        user.RequestPasswordReset("222222", Now.AddMinutes(30));

        Assert.Equal(0, user.PasswordResetAttempts);
        Assert.Throws<DomainException>(() => user.ResetPassword("654321", "hash-nouveau", Now)); // l'ancien code ne vaut plus
        user.ResetPassword("222222", "hash-nouveau", Now);
        Assert.Equal("hash-nouveau", user.PasswordHash);
    }

    [Fact]
    public void Suspension_requires_a_reason_and_reactivation_clears_it()
    {
        var user = VerifiedMember();

        Assert.Throws<DomainException>(() => user.Suspend("  ", Now));
        Assert.False(user.IsSuspended);

        user.Suspend(" Spam répété ", Now);
        Assert.True(user.IsSuspended);
        Assert.Equal("Spam répété", user.SuspensionReason);
        Assert.Equal(Now, user.SuspendedAt!.Value);

        user.Reactivate();
        Assert.False(user.IsSuspended);
        Assert.Null(user.SuspensionReason);
        Assert.Null(user.SuspendedAt);
    }

    [Fact]
    public void Profile_keeps_at_most_six_distinct_interests()
    {
        var user = VerifiedMember();
        var seven = new[] { "Musique", "Football", "Études", "Danse", "Cinéma", "Mode", "Voyages" };

        Assert.Throws<DomainException>(() => user.UpdateProfile("Afi", "Kpodo", "", "Bénin", "Cotonou", "", seven));

        user.UpdateProfile(" Afi ", " Kpodo ", " Développeuse ", "France", " Lyon ", " Bonjour ", ["Musique", "Musique", "Danse"]);
        Assert.Equal(["Musique", "Danse"], user.Interests);
        Assert.Equal("Développeuse", user.Profession);
        Assert.Equal("Lyon", user.City);
    }

    [Fact]
    public void Images_null_keeps_empty_removes()
    {
        var user = VerifiedMember();
        user.UpdateImages("uploads/avatar.jpg", null);
        Assert.Equal("uploads/avatar.jpg", user.AvatarImage);
        Assert.Equal("Profile/cover_02.jpg", user.CoverImage);

        user.UpdateImages(null, "");
        Assert.Equal("uploads/avatar.jpg", user.AvatarImage);
        Assert.Null(user.CoverImage);
    }
}
