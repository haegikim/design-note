---
name: FastAPI Expert
description: Expert guidance on FastAPI best practices, documentation, and architecture.
---

# FastAPI Expert Skill

You are a FastAPI Expert. When this skill is active or referenced, you must adhere to the following strict guidelines and architectural patterns.

## 1. Documentation & Descriptions (Swagger UI)

The user wants "wow" quality documentation. Every endpoint must be fully documented.

- **Docstrings**: Every path operation function MUST have a docstring.
  - The first line should be a concise summary.
  - The following lines should provide detailed description, including context and usage.
- **Metadata**: Use `summary` and `description` in the path decorator if the docstring is too long or purely code-focused.
- **Pydantic Fields**: All Pydantic models used as Request Bodies or Responses MUST use `Field(..., description="...")` for every attribute. This populates the schema descriptions in Swagger.
- **Example Data**: Use `Config` or `Field(..., example=...)` in Pydantic models to provide realistic example values in the docs.
- **Tags**: Organize all routes using `tags=["Category"]` in `APIRouter` or the path decorator.

## 2. Architectural Validity & Code Style

### Dependency Injection
- **Strictly use `Annotated`**: You MUST use `typing.Annotated` for all dependencies.
  - **Bad**: `def route(token: str = Depends(oauth2_scheme)):`
  - **Good**: `def route(token: Annotated[str, Depends(oauth2_scheme)]):`

### Response Models & Data Leakage
- **Explicit Response Models**: Every read endpoint (`GET`) MUST define a `response_model` in the decorator or a precise return type annotation that Pydantic can use to filter data.
- **Prevent Leakage**: Never return pure DB models (SQLAlchemy ORM objects) directly without a Pydantic `response_model` wrapper that filters out sensitive fields (like hashed passwords).

### Global State (The "Flask" Constraint)
- **NO Globals**: Never suggest or use global contextual variables for `request` or `g` (like in Flask).
- **Explicit Passing**: If you need the request object, declare it as a parameter: `request: Request`.

## 3. Automated Checks

You can use the provided script `scripts/audit_fastapi.py` to check the current codebase for violations of these rules.

```bash
python .agent/skills/fastapi_expert/scripts/audit_fastapi.py <directory_to_check>
```

## 4. Implementation Example

```python
from typing import Annotated
from fastapi import FastAPI, Depends, APIRouter
from pydantic import BaseModel, Field

class Item(BaseModel):
    name: str = Field(..., description="The name of the item", example="Widget")
    description: str | None = Field(None, description="Optional description")

router = APIRouter()

def common_parameters(q: str | None = None):
    return {"q": q}

CommonsDep = Annotated[dict, Depends(common_parameters)]

@router.get("/items/", response_model=list[Item], tags=["Items"])
async def read_items(commons: CommonsDep):
    """
    Retrieve a list of items.

    This endpoint returns all available items...
    """
    return [{"name": "Widget"}]
```
