using Microsoft.AspNetCore.Mvc;
using TCMS.Backend.DTOs;
using TCMS.Backend.Services;

namespace TCMS.Backend.Controllers;

[ApiController]
[Route("api/auth")]
public class AuthController : ControllerBase
{
    private readonly AuthService _authService;

    public AuthController(AuthService authService)
    {
        _authService = authService;
    }

    [HttpPost("customer/register")]
    public async Task<IActionResult> CustomerRegister(
        RegisterCustomerRequest request)
    {
        var result = await _authService
            .RegisterCustomerAsync(request);

        if (result == null)
            return Conflict(new
            {
                message = "This phone number is already registered."
            });

        return StatusCode(StatusCodes.Status201Created, result);
    }

    [HttpPost("customer/login")]
    public async Task<IActionResult> CustomerLogin(
        CustomerLoginRequest request)
    {
        var result = await _authService
            .CustomerLoginAsync(request);

        if (result == null)
            return Unauthorized(new
            {
                message = "Invalid phone number or password."
            });

        return Ok(result);
    }

    [HttpPost("employee/login")]
    public async Task<IActionResult> EmployeeLogin(
        EmployeeLoginRequest request)
    {
        var result = await _authService
            .EmployeeLoginAsync(request);

        if (result == null)
            return Unauthorized(new
            {
                message = "Invalid national ID."
            });

        return Ok(result);
    }
}
