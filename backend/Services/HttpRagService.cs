using System.Net.Http.Json;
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

        using var response = await _httpClient
            .PostAsJsonAsync(endpoint, request);

        response.EnsureSuccessStatusCode();

        var result = await response.Content
            .ReadFromJsonAsync<RagResponse>();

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