using System.Net.Http.Json;
using System.Text.Json;
using TCMS.Backend.DTOs;
using TCMS.Backend.Interfaces;

namespace TCMS.Backend.Services;

public class HttpRagService : IRagService
{
    private readonly HttpClient _httpClient;
    private readonly IConfiguration _configuration;

    public HttpRagService(
        HttpClient httpClient,
        IConfiguration configuration)
    {
        _httpClient = httpClient;
        _configuration = configuration;
    }

    public async Task<RagResponse> GetSuggestionAsync(
        RagRequest request)
    {
        var endpoint = _configuration["Rag:Endpoint"]
            ?? throw new InvalidOperationException(
                "RAG endpoint is missing.");

        var payload = new
        {
            complaintId = request.ComplaintId,
            category = request.Category,
            description = request.Description
        };

        using var response = await _httpClient
            .PostAsJsonAsync(endpoint, payload);

        response.EnsureSuccessStatusCode();

        var rawJson = await response.Content.ReadAsStringAsync();

        var result = JsonSerializer.Deserialize<RagResponse>(
            rawJson,
            new JsonSerializerOptions
            {
                PropertyNameCaseInsensitive = true
            });

        if (result == null ||
            string.IsNullOrWhiteSpace(result.Suggestion))
        {
            throw new InvalidOperationException(
                "Invalid response from RAG service.");
        }

        result.IsMock = false;

        return result;
    }
}
