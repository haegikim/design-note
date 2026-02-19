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

    owner = relationship("User", back_populates="entries")
    images = relationship("JournalImage", back_populates="entry", cascade="all, delete-orphan")

class JournalImage(Base):
    __tablename__ = "journal_images"

    id = Column(Integer, primary_key=True, index=True)
    entry_id = Column(Integer, ForeignKey("journal_entries.id"))
    storage_key = Column(String, nullable=False)
    thumb_key = Column(String)
    width = Column(Integer)
    height = Column(Integer)
    
    entry = relationship("JournalEntry", back_populates="images")
