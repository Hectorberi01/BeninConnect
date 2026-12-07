namespace BeninConnect.Modules.Voyages.Application.Dtos;

public sealed record TravelerScore(double RatingAverage, int RatingCount, int Deliveries, bool Trusted);
