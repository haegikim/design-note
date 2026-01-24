import pytest
from unittest.mock import MagicMock, patch
from backend.app.db.session import get_db

def test_get_db_session_lifecycle():
    """
    Test that get_db yields a session and closes it afterwards.
    """
    # Mock the SessionLocal class/function in the app.db.session module
    with patch("backend.app.db.session.SessionLocal") as mock_session_local:
        # Create a mock session object that SessionLocal() will return
        mock_db_instance = MagicMock()
        mock_session_local.return_value = mock_db_instance

        # Create the generator
        db_generator = get_db()

        # Get the value yielded by the generator
        yielded_db = next(db_generator)

        # Assert that the yielded value is our mock session
        assert yielded_db == mock_db_instance
        
        # Verify SessionLocal was called to create the session
        mock_session_local.assert_called_once()

        # Verify close() has NOT been called yet
        mock_db_instance.close.assert_not_called()

        # Resume the generator to trigger the finally block
        try:
            next(db_generator)
        except StopIteration:
            pass

        # Verify close() IS called now
        mock_db_instance.close.assert_called_once()
