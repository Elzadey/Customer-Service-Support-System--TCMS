$ErrorActionPreference = "Stop"

$baseUrl = "http://localhost:5094/api"

$script:passed = 0
$script:failed = 0

function Request {
    param(
        [string]$Method,
        [string]$Path,
        $Body = $null,
        [string]$Token = "",
        [int]$Expected = 200
    )

    $headers = @{}

    if ($Token) {
        $headers["Authorization"] = "Bearer $Token"
    }

    $params = @{
        Uri = "$baseUrl$Path"
        Method = $Method
        Headers = $headers
        UseBasicParsing = $true
        TimeoutSec = 40
    }

    if ($null -ne $Body) {
        $params["ContentType"] = "application/json"
        $params["Body"] = ConvertTo-Json -InputObject $Body -Depth 10
    }

    $data = $null

    try {
        $response = Invoke-WebRequest @params
        $status = [int]$response.StatusCode

        if ($response.Content) {
            $data = ConvertFrom-Json -InputObject $response.Content
        }
    }
    catch {
        if ($null -eq $_.Exception.Response) {
            throw
        }

        $status = [int]$_.Exception.Response.StatusCode
    }

    if ($status -ne $Expected) {
        throw "Expected HTTP $Expected but received $status"
    }

    return $data
}

function Test {
    param(
        [string]$Name,
        [scriptblock]$Action
    )

    try {
        & $Action | Out-Null
        $script:passed++

        Write-Host "[PASS] $Name" -ForegroundColor Green
    }
    catch {
        $script:failed++

        Write-Host "[FAIL] $Name" -ForegroundColor Red
        Write-Host $_.Exception.Message
    }
}

function Assert {
    param([bool]$Condition, [string]$Message)

    if (-not $Condition) {
        throw $Message
    }
}

Write-Host "`n===== TCMS INTEGRATION TESTS =====`n"

# HEALTH CHECK

Test "Database connection" {
    $result = Request -Method GET -Path "/health"

    Assert ($result.database -eq "Connected") `
        "Database is not connected"
}

# AUTHENTICATION

Test "Customer login" {
    $result = Request -Method POST `
        -Path "/auth/customer/login" `
        -Body @{
            phoneNumber = "01000000001"
            password = "Test1234"
        }

    Assert ($result.role -eq "Customer") "Invalid role"
    Assert (-not [string]::IsNullOrWhiteSpace($result.token)) "Missing token"

    $script:customerToken = $result.token
}

Test "Invalid customer password" {
    Request -Method POST `
        -Path "/auth/customer/login" `
        -Body @{
            phoneNumber = "01000000001"
            password = "WrongPassword"
        } -Expected 401
}

Test "Employee login" {
    $result = Request -Method POST `
        -Path "/auth/employee/login" `
        -Body @{
            nationalId = "00000000000001"
        }

    Assert ($result.role -eq "Employee") "Invalid role"
    Assert (-not [string]::IsNullOrWhiteSpace($result.token)) "Missing token"

    $script:employeeToken = $result.token
}

Test "Invalid employee login" {
    Request -Method POST `
        -Path "/auth/employee/login" `
        -Body @{
            nationalId = "00000000000009"
        } -Expected 401
}

Test "Second customer login" {
    $result = Request -Method POST `
        -Path "/auth/customer/login" `
        -Body @{
            phoneNumber = "01000000002"
            password = "Test1234"
        }

    Assert (-not [string]::IsNullOrWhiteSpace($result.token)) "Missing token"

    $script:secondCustomerToken = $result.token
}

if (-not $customerToken -or
    -not $employeeToken -or
    -not $secondCustomerToken) {

    Write-Host "Authentication setup failed." -ForegroundColor Red
    exit 1
}

# COMPLAINT MANAGEMENT

Test "Create complaint" {
    $result = Request -Method POST `
        -Path "/complaints" `
        -Token $customerToken `
        -Body @{
            category = "Internet"
            description = "Automated integration test complaint."
        } -Expected 201

    Assert ($result.id -gt 0) "Invalid complaint ID"
    Assert ($result.status -eq "Pending") "Invalid initial status"

    $script:complaintId = $result.id
}

if (-not $complaintId) {
    Write-Host "Complaint setup failed." -ForegroundColor Red
    exit 1
}

Test "Customer retrieves own complaints" {
    $result = Request -Method GET `
        -Path "/complaints/my" `
        -Token $customerToken

    Assert ($result.id -contains $complaintId) "Complaint not found"
}

Test "Employee retrieves all complaints" {
    $result = Request -Method GET `
        -Path "/complaints" `
        -Token $employeeToken

    Assert ($result.id -contains $complaintId) "Complaint not found"
}

Test "Invalid status transition" {
    Request -Method PATCH `
        -Path "/complaints/$complaintId/status" `
        -Token $employeeToken `
        -Body @{
            status = "Resolved"
            resolution = "Test"
        } -Expected 409
}

Test "Employee accepts complaint" {
    $result = Request -Method PATCH `
        -Path "/complaints/$complaintId/status" `
        -Token $employeeToken `
        -Body @{
            status = "InProgress"
            notes = "Automated test"
        }

    Assert ($result.status -eq "InProgress") "Status update failed"
}

# RAG

Test "Mock RAG suggestion" {
    $result = Request -Method POST `
        -Path "/complaints/$complaintId/suggest" `
        -Token $employeeToken

    Assert ($result.isMock -eq $true) "Mock mode is disabled"
    Assert (-not [string]::IsNullOrWhiteSpace($result.suggestion)) "Empty suggestion"
}

Test "Customer cannot request RAG suggestion" {
    Request -Method POST `
        -Path "/complaints/$complaintId/suggest" `
        -Token $customerToken `
        -Expected 403
}

# RESOLUTION

Test "Resolution is required" {
    Request -Method PATCH `
        -Path "/complaints/$complaintId/status" `
        -Token $employeeToken `
        -Body @{
            status = "Resolved"
        } -Expected 400
}

Test "Employee resolves complaint" {
    $result = Request -Method PATCH `
        -Path "/complaints/$complaintId/status" `
        -Token $employeeToken `
        -Body @{
            status = "Resolved"
            resolution = "Connection restored."
        }

    Assert ($result.status -eq "Resolved") "Resolution failed"
}

Test "Complaint history" {
    $result = Request -Method GET `
        -Path "/complaints/$complaintId/history" `
        -Token $customerToken

    $actual = @($result | ForEach-Object { $_.status })

    Assert (($actual -join ",") -eq "Pending,InProgress,Resolved") `
        "Incorrect complaint history"
}

# AUTHORIZATION

Test "Unauthorized request" {
    Request -Method GET `
        -Path "/complaints" `
        -Expected 401
}

Test "Customer cannot view all complaints" {
    Request -Method GET `
        -Path "/complaints" `
        -Token $customerToken `
        -Expected 403
}

Test "Customer cannot update complaint status" {
    Request -Method PATCH `
        -Path "/complaints/$complaintId/status" `
        -Token $customerToken `
        -Body @{
            status = "InProgress"
        } -Expected 403
}

Test "Employee cannot create complaint" {
    Request -Method POST `
        -Path "/complaints" `
        -Token $employeeToken `
        -Body @{
            category = "Internet"
            description = "Unauthorized complaint."
        } -Expected 403
}

Test "Complaint ownership protection" {
    Request -Method GET `
        -Path "/complaints/$complaintId" `
        -Token $secondCustomerToken `
        -Expected 403
}

Test "Complaint history protection" {
    Request -Method GET `
        -Path "/complaints/$complaintId/history" `
        -Token $secondCustomerToken `
        -Expected 403
}

Test "Resolved complaint cannot be reopened" {
    Request -Method PATCH `
        -Path "/complaints/$complaintId/status" `
        -Token $employeeToken `
        -Body @{
            status = "InProgress"
        } -Expected 409
}

# FINAL REPORT

Write-Host "`n===== TEST SUMMARY ====="

Write-Host "Passed: $passed" -ForegroundColor Green
Write-Host "Failed: $failed" -ForegroundColor Red
Write-Host "Total:  $($passed + $failed)"

if ($failed -eq 0) {
    Write-Host "`nALL INTEGRATION TESTS PASSED" `
        -ForegroundColor Green

    exit 0
}

exit 1