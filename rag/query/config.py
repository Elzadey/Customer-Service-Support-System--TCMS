import os
from pathlib import Path
from dotenv import load_dotenv

# Load .env from TCMS root directory
ENV_PATH = Path(__file__).resolve().parents[2] / ".env"
load_dotenv(ENV_PATH)

# Supabase
SUPABASE_URL = os.getenv("SUPABASE_URL", "")
SUPABASE_SERVICE_KEY = os.getenv("SUPABASE_SERVICE_KEY", "")

# Retrieval
SIMILARITY_THRESHOLD = float(os.getenv("SIMILARITY_THRESHOLD", "0.45"))
TOP_K = int(os.getenv("TOP_K", "5"))                      # candidates fetched from the database
MAX_CONTEXT_CHUNKS = int(os.getenv("MAX_CONTEXT_CHUNKS", "3"))  # chunks given to the LLM
CATEGORY_BOOST = float(os.getenv("CATEGORY_BOOST", "0.06"))     # small bonus when the category matches
RELATIVE_MARGIN = float(os.getenv("RELATIVE_MARGIN", "0.12"))   # drop chunks much weaker than the best one

# LLM
LLM_PROVIDER = os.getenv("LLM_PROVIDER", "groq")
LLM_API_KEY = os.getenv("LLM_API_KEY", "")
LLM_MODEL = os.getenv("LLM_MODEL", "openai/gpt-oss-120b")
# Model used to turn the complaint (Arabic or English) into a short English search query.
# Leave empty to use LLM_MODEL.
LLM_REWRITE_MODEL = os.getenv("LLM_REWRITE_MODEL", "") or LLM_MODEL
