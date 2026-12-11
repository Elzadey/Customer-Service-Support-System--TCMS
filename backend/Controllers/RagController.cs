using System.Text.Json;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using TCMS.Backend.DTOs;
using TCMS.Backend.Interfaces;

namespace TCMS.Backend.Controllers;

[ApiController]
[Route("api/rag")]
public class RagController : ControllerBase
{
    private readonly IRagService _ragService;

    public RagController(IRagService ragService)
    {
        _ragService = ragService;
    }

    public class CustomerSuggestRequest
    {
        public int? ComplaintId { get; set; }
        public string Category { get; set; } = string.Empty;
        public string Description { get; set; } = string.Empty;
    }

    [HttpPost("customer/suggest")]
    [AllowAnonymous]
    public async Task<IActionResult> SuggestForCustomer(
        [FromBody] CustomerSuggestRequest body)
    {
        if (string.IsNullOrWhiteSpace(body.Description))
            return BadRequest(new { message = "Description is required." });

        var request = new RagRequest
        {
            ComplaintId = body.ComplaintId ?? 0,
            Category = string.IsNullOrWhiteSpace(body.Category) ? "General" : body.Category.Trim(),
            Description = body.Description.Trim()
        };

        try
        {
            var response = await _ragService.GetSuggestionAsync(request);
            return Ok(response);
        }
        catch (HttpRequestException)
        {
            return StatusCode(503, new { message = "RAG service is unavailable." });
        }
        catch (TaskCanceledException)
        {
            return StatusCode(504, new { message = "RAG service request timed out." });
        }
        catch (JsonException)
        {
            return StatusCode(502, new { message = "Invalid response from RAG service." });
        }
        catch (InvalidOperationException ex)
        {
            return StatusCode(502, new { message = ex.Message });
        }
    }
}
