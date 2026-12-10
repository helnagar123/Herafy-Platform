namespace Herafy.Domain.Enums;

public enum ProviderType { Craftsman = 1, Company }

public enum OtpPurpose { EmailConfirmation = 1, PasswordReset = 2, PhoneVerification = 3 }

public enum VerificationStatus { NotSubmitted = 1, Pending, Approved, Rejected }

public enum ServiceApprovalStatus { Pending = 1, Approved, Rejected }

public enum PricingModel { Fixed = 1, PerUnit, Negotiable }

public enum ApartmentCondition { RedBrick = 1, SemiFinished, Finished, NeedsRenovation }

public enum FinishingLevel { Standard = 1, Lux, SuperLux, UltraLux }

public enum ServiceRequestType { Open = 1, Direct }

public enum ServiceRequestStatus { Open = 1, Booked, Completed, Cancelled, Expired }

public enum OfferStatus { Pending = 1, Accepted, Rejected, Withdrawn }

public enum ReviewStatus { Visible = 1, Hidden }

public enum ReportStatus { Open = 1, UnderReview, Resolved, Dismissed }

public enum NotificationType
{
    NewRequest = 1,
    NewOffer,
    OfferAccepted,
    OfferRejected,
    BookingCancelled,
    BookingCompleted,
    NewReview,
    VerificationResult
}