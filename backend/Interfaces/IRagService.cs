using TCMS.Backend.DTOs;

namespace TCMS.Backend.Interfaces;

public interface IRagService
{
	Task<RagResponse> GetSuggestionAsync(
		RagRequest request);
}