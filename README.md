# Design Note

A mobile journaling app for industrial design students to build a daily observation habit.

## Project Structure
- `mobile/`: Flutter application (Feature-first architecture)
- `backend/`: FastAPI backend (Python 3.11)
- `docs/`: Design and planning documentation

## Getting Started

### Backend (FastAPI)
1.  Navigate to `backend/`
2.  Install dependencies:
    ```bash
    pip install -r requirements.txt
    ```
3.  Run the server:
    ```bash
    uvicorn app.main:app --reload
    ```
    API will be available at `http://localhost:8000`.
    Interactive docs at `http://localhost:8000/docs`.

### Mobile (Flutter)
1.  Navigate to `mobile/`
2.  Get dependencies:
    ```bash
    flutter pub get
    ```
3.  Run the app:
    ```bash
    flutter run
    ```

## Current Features (MVP)
- **Journaling**: Create daily entries with Good/Bad/Proposed Change critiques.
- **Streak System**: Enforces "4 entries/week" with "max 3 consecutive grace days".
- **Offline First**: Entries are saved locally (Isar DB) and synced to backend.
- **Location**: Browse design-relevant spots (Mock data for Seoul).

## Testing
- **Backend**: `pytest`
- **Mobile**: `flutter test`
