using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using TCMS.Backend.DTOs;
using TCMS.Backend.Services;
using TCMS.Backend.Interfaces;
using System.Text.Json;

namespace TCMS.Backend.Controllers;

[ApiController]
[Route("api/complaints")]
[Authorize]
public class ComplaintController : ControllerBase
{
    private readonly ComplaintService _complaintService;
    private readonly IRagService _ragService;

    public ComplaintController(
        ComplaintService complaintService,
        IRagService ragService)
    {
        _complaintService = complaintService;
        _ragService = ragService;
    }

    private int GetUserId()
    {
        return int.Parse(
            User.FindFirstValue(
                ClaimTypes.NameIdentifier)!);
    }

    // Create complaint - Customer only
    [HttpPost]
    [Authorize(Roles = "Customer")]
    public async Task<IActionResult> CreateComplaint(
        CreateComplaintRequest request)
    {
        int customerId = GetUserId();

        int complaintId = await _complaintService
            .CreateComplaintAsync(customerId, request);

        return CreatedAtAction(
            nameof(GetComplaintById),
            new { id = complaintId },
            new
            {
                id = complaintId,
                status = "Pending",
                message = "Complaint submitted successfully."
            });
    }

    // Get customer's own complaints
    [HttpGet("my")]
    [Authorize(Roles = "Customer")]
    public async Task<IActionResult> GetMyComplaints()
    {
        int customerId = GetUserId();

        var complaints = await _complaintService
            .GetCustomerComplaintsAsync(customerId);

        return Ok(complaints);
    }

    // Get all complaints - Employee only
    [HttpGet]
    [Authorize(Roles = "Employee")]
    public async Task<IActionResult> GetAllComplaints()
    {
        var complaints = await _complaintService
            .GetAllComplaintsAsync();

        return Ok(complaints);
    }

    // Get complaint details
    [HttpGet("{id:int}")]
    [Authorize(Roles = "Customer,Employee")]
    public async Task<IActionResult> GetComplaintById(int id)
    {
        var complaint = await _complaintService
            .GetComplaintByIdAsync(id);

        if (complaint == null)
            return NotFound(new
            {
                message = "Complaint not found."
            });

        if (User.IsInRole("Customer") &&
            complaint.CustomerId != GetUserId())
        {
            return Forbid();
        }

        return Ok(complaint);
    }

    // Update complaint status - Employee only
    [HttpPatch("{id:int}/status")]
    [Authorize(Roles = "Employee")]
    public async Task<IActionResult> UpdateStatus(
        int id,
        UpdateComplaintStatusRequest request)
    {
        int employeeId = GetUserId();

        string result = await _complaintService
            .UpdateComplaintStatusAsync(
                id, employeeId, request);

        return result switch
        {
            "Success" => Ok(new
            {
                message = "Status updated successfully.",
                status = request.Status
            }),

            "NotFound" => NotFound(new
            {
                message = "Complaint not found."
            }),

            "Forbidden" => Forbid(),

            "InvalidTransition" => Conflict(new
            {
                message = "Invalid status transition."
            }),

            "ResolutionRequired" => BadRequest(new
            {
                message = "Resolution is required."
            }),

            _ => StatusCode(500, new
            {
                message = "Unexpected error."
            })
        };
    }

    // Get complaint history
    [HttpGet("{id:int}/history")]
    [Authorize(Roles = "Customer,Employee")]
    public async Task<IActionResult> GetHistory(int id)
    {
        var complaint = await _complaintService
            .GetComplaintByIdAsync(id);

        if (complaint == null)
            return NotFound(new
            {
                message = "Complaint not found."
            });

        if (User.IsInRole("Customer") &&
            complaint.CustomerId != GetUserId())
        {
            return Forbid();
        }

        var history = await _complaintService
            .GetComplaintHistoryAsync(id);

        if (User.IsInRole("Customer"))
        {
            return Ok(history.Select(item => new
            {
                item.Id,
                item.ComplaintId,
                item.Status,
                item.UpdatedAt
            }));
        }

        return Ok(history);
    }

    [HttpPost("{id:int}/suggest")]
    [Authorize(Roles = "Employee")]
    public async Task<IActionResult> GetSuggestion(int id)
    {
        var complaint = await _complaintService
            .GetComplaintByIdAsync(id);

        if (complaint == null)
        {
            return NotFound(new
            {
                message = "Complaint not found."
            });
        }

        var request = new RagRequest
        {
            ComplaintId = complaint.Id,
            Category = complaint.Category,
            Description = complaint.Description
        };

        try
        {
            var response = await _ragService
                .GetSuggestionAsync(request);

            return Ok(response);
        }
        catch (HttpRequestException)
        {
            return StatusCode(503, new
            {
                message = "RAG service is unavailable."
            });
        }
        catch (TaskCanceledException)
        {
            return StatusCode(504, new
            {
                message = "RAG service request timed out."
            });
        }
        catch (JsonException)
        {
            return StatusCode(502, new
            {
                message = "Invalid response from RAG service."
            });
        }
        catch (InvalidOperationException)
        {
            return StatusCode(502, new
            {
                message = "RAG service returned an invalid result."
            });
        }
    }
}