namespace BeninConnect.Modules.Voyages.Domain;

public enum TripHiddenReason
{
    None,
    Reports,
    Admin,
    /// <summary>Voyageur suspendu par la modération.</summary>
    Suspended
}
