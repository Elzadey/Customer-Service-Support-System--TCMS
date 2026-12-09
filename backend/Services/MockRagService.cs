using TCMS.Backend.DTOs;
using TCMS.Backend.Interfaces;

namespace TCMS.Backend.Services;

public class MockRagService : IRagService
{
    public Task<RagResponse> GetSuggestionAsync(
        RagRequest request)
    {
        string suggestion = request.Category switch
        {
            "Internet" =>
                "Check router configuration, restart the router, " +
                "and verify the connection status.",

            "Billing" =>
                "Review the customer's billing history " +
                "and verify recent transactions.",

            "Network" =>
                "Check network coverage and investigate " +
                "possible service outages.",

            "TechnicalSupport" =>
                "Perform basic troubleshooting and " +
                "escalate the issue if necessary.",

            _ =>
                "Review complaint details and escalate " +
                "to the appropriate department."
        };

        var response = new RagResponse
        {
            Suggestion = suggestion,

            Sources = new List<string>
            {
                "Mock Knowledge Base"
            },

            IsMock = true
        };

        return Task.FromResult(response);
    }
}