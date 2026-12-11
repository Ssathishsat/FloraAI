"""Pytest configuration for async tests with a test database."""
import os
import pytest

# Use an in-memory SQLite database for tests (override DATABASE_URL)
os.environ["DATABASE_URL"] = "sqlite+aiosqlite:///./test_floraai.db"
os.environ["SECRET_KEY"] = "test_secret_key_for_pytest_only"
os.environ["PLANTNET_API_KEY"] = ""  # placeholder tests only
os.environ["OPENAI_API_KEY"] = ""    # placeholder tests only

pytest_plugins = ("anyio",)
