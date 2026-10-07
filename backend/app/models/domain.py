from sqlalchemy import Column, Integer, String, DateTime, ForeignKey, Boolean, Float, JSON, UniqueConstraint
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from ..db.session import Base

class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True)
    email = Column(String, unique=True, index=True, nullable=False)
    hashed_password = Column(String, nullable=False)
    full_name = Column(String)
    timezone = Column(String, default="UTC")
    preferred_journal_time = Column(String) # e.g., "21:00"
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), onupdate=func.now())
    is_active = Column(Boolean, default=True)

    entries = relationship("JournalEntry", back_populates="owner")
    remixes = relationship("AIRemix", back_populates="owner")

class JournalEntry(Base):
    __tablename__ = "journal_entries"
    __table_args__ = (
        UniqueConstraint("user_id", "client_entry_id", name="uq_journal_entry_user_client_entry_id"),
    )

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"))
    entry_date = Column(DateTime, nullable=False) # Local date of entry
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), onupdate=func.now())
    status = Column(String, default="draft") # draft, submitted
    
    client_entry_id = Column(String, index=True, nullable=True) # UUID from client

    lat = Column(Float, nullable=True)
    lng = Column(Float, nullable=True)
    venue_name = Column(String, nullable=True)
    
    # Critique Fields (Mandatory for submitted)
    good_text = Column(String, nullable=True)
    bad_text = Column(String, nullable=True)
    proposed_change_text = Column(String, nullable=True)
    
    ratings = Column(JSON, nullable=True)

    outfit_id = Column(Integer, ForeignKey("daily_outfits.id"), nullable=True)
    remix_id = Column(Integer, ForeignKey("ai_remixes.id"), nullable=True)
    remix_image_url = Column(String, nullable=True)

    owner = relationship("User", back_populates="entries")
    images = relationship("JournalImage", back_populates="entry", cascade="all, delete-orphan")
    outfit = relationship("DailyOutfit", back_populates="entries")
    remix = relationship("AIRemix")

class JournalImage(Base):
    __tablename__ = "journal_images"

    id = Column(Integer, primary_key=True, index=True)
    entry_id = Column(Integer, ForeignKey("journal_entries.id"))
    storage_key = Column(String, nullable=False)
    thumb_key = Column(String)
    width = Column(Integer)
    height = Column(Integer)
    
    entry = relationship("JournalEntry", back_populates="images")

class WeeklyTheme(Base):
    __tablename__ = "weekly_themes"
    __table_args__ = (
        UniqueConstraint("iso_year", "week_number", name="uq_weekly_theme_year_week"),
    )

    id = Column(Integer, primary_key=True, index=True)
    iso_year = Column(Integer, nullable=False, default=2026, index=True)
    week_number = Column(Integer, nullable=False, index=True)
    title = Column(String, nullable=False)
    description = Column(String, nullable=False)
    status = Column(String, default="published")  # draft, published, archived
    created_at = Column(DateTime(timezone=True), server_default=func.now())

class DailyOutfit(Base):
    __tablename__ = "daily_outfits"

    id = Column(Integer, primary_key=True, index=True)
    date = Column(String, unique=True, index=True, nullable=False) # Format: YYYY-MM-DD
    title = Column(String, nullable=False)
    image_url = Column(String, nullable=False)
    thumbnail_url = Column(String, nullable=True)
    category = Column(String, default="Tailoring & Wool")
    designer_or_source = Column(String, nullable=True)
    materials = Column(JSON, nullable=True) # list of objects e.g. [{"name": "Heavy Bouclé Wool", "weight": "580gsm"}]
    palette = Column(JSON, nullable=True) # list of hex codes e.g. ["#1E293B", "#8C7A6B"]
    critique_prompt = Column(String, nullable=False)
    ai_analysis = Column(JSON, nullable=True) # structured notes e.g. {"silhouette": "Boxy", "drape": "Structured"}
    weekly_theme = Column(String, nullable=True) # e.g. "Architectural Tailoring & Wool"
    week_number = Column(Integer, nullable=True) # ISO week number e.g. 36
    is_look_of_the_week = Column(Boolean, default=False)
    curator_note = Column(String, nullable=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now())

    entries = relationship("JournalEntry", back_populates="outfit")
    remixes = relationship("AIRemix", back_populates="outfit")

class AIRemix(Base):
    __tablename__ = "ai_remixes"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False, index=True)
    outfit_id = Column(Integer, ForeignKey("daily_outfits.id"), nullable=False, index=True)
    source_remix_id = Column(Integer, ForeignKey("ai_remixes.id"), nullable=True)
    tweak_prompt = Column(String, nullable=False)
    preset_style = Column(String, nullable=True)
    compiled_prompt = Column(String, nullable=True)
    remixed_image_url = Column(String, nullable=False)
    storage_key = Column(String, nullable=True)
    physics_analysis = Column(String, nullable=True)
    predicted_materials = Column(JSON, nullable=True)
    status = Column(String, default="completed") # queued, running, completed, failed
    created_at = Column(DateTime(timezone=True), server_default=func.now())

    owner = relationship("User", back_populates="remixes")
    outfit = relationship("DailyOutfit", back_populates="remixes")
