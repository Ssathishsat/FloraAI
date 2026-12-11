"""Initial FloraAI schema

Revision ID: 0001
Revises:
Create Date: 2026-01-01
"""
from alembic import op
import sqlalchemy as sa
from sqlalchemy.dialects import postgresql

revision = "0001"
down_revision = None
branch_labels = None
depends_on = None


def upgrade() -> None:
    # users
    op.create_table(
        "users",
        sa.Column("id", sa.String, primary_key=True),
        sa.Column("name", sa.String(120), nullable=False),
        sa.Column("email", sa.String(254), nullable=False, unique=True),
        sa.Column("hashed_password", sa.String(255), nullable=False),
        sa.Column("avatar_url", sa.Text),
        sa.Column("language", sa.String(10), server_default="en"),
        sa.Column("is_active", sa.Boolean, server_default=sa.true()),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.func.now()),
        sa.Column("updated_at", sa.DateTime(timezone=True), server_default=sa.func.now()),
    )
    op.create_index("ix_users_email", "users", ["email"])

    # plants
    op.create_table(
        "plants",
        sa.Column("id", sa.String, primary_key=True),
        sa.Column("scientific_name", sa.String(255), nullable=False, unique=True),
        sa.Column("common_name", sa.String(255), nullable=False),
        sa.Column("family", sa.String(120)),
        sa.Column("category", sa.String(80)),
        sa.Column("description", sa.Text),
        sa.Column("image_url", sa.Text),
        sa.Column("physical_characteristics", postgresql.JSONB, server_default="[]"),
        sa.Column("habitat_distribution", postgresql.JSONB, server_default="[]"),
        sa.Column("parts_of_plant", postgresql.JSONB, server_default="[]"),
        sa.Column("food_culinary_uses", postgresql.JSONB, server_default="[]"),
        sa.Column("traditional_uses", postgresql.JSONB, server_default="[]"),
        sa.Column("agricultural_uses", postgresql.JSONB, server_default="[]"),
        sa.Column("commercial_industrial_uses", postgresql.JSONB, server_default="[]"),
        sa.Column("traditional_medicinal_uses", postgresql.JSONB, server_default="[]"),
        sa.Column("scientifically_supported_properties", postgresql.JSONB, server_default="[]"),
        sa.Column("evidence_limitations", sa.Text),
        sa.Column("toxicity_warnings", postgresql.JSONB, server_default="[]"),
        sa.Column("safety_precautions", postgresql.JSONB, server_default="[]"),
        sa.Column("information_sources", postgresql.JSONB, server_default="[]"),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.func.now()),
        sa.Column("updated_at", sa.DateTime(timezone=True), server_default=sa.func.now()),
    )
    op.create_index("ix_plants_scientific_name", "plants", ["scientific_name"])

    # plant_edibility
    op.create_table(
        "plant_edibility",
        sa.Column("id", sa.String, primary_key=True),
        sa.Column("plant_id", sa.String, sa.ForeignKey("plants.id", ondelete="CASCADE"), unique=True),
        sa.Column("status", sa.String(20), server_default="unknown"),
        sa.Column("edible_parts", postgresql.JSONB, server_default="[]"),
        sa.Column("preparation_requirements", postgresql.JSONB, server_default="[]"),
        sa.Column("allergy_warnings", postgresql.JSONB, server_default="[]"),
        sa.Column("interactions", postgresql.JSONB, server_default="[]"),
        sa.Column("notes", sa.Text),
    )

    # plant_research_references
    op.create_table(
        "plant_research_references",
        sa.Column("id", sa.String, primary_key=True),
        sa.Column("plant_id", sa.String, sa.ForeignKey("plants.id", ondelete="CASCADE")),
        sa.Column("title", sa.Text, nullable=False),
        sa.Column("authors", sa.Text),
        sa.Column("year", sa.String(10)),
        sa.Column("journal", sa.Text),
        sa.Column("url", sa.Text),
    )

    # plant_diseases
    op.create_table(
        "plant_diseases",
        sa.Column("id", sa.String, primary_key=True),
        sa.Column("plant_id", sa.String, sa.ForeignKey("plants.id", ondelete="CASCADE")),
        sa.Column("disease_name", sa.String(200), nullable=False),
        sa.Column("symptoms", postgresql.JSONB, server_default="[]"),
        sa.Column("causes", postgresql.JSONB, server_default="[]"),
        sa.Column("prevention", postgresql.JSONB, server_default="[]"),
        sa.Column("confidence", sa.Float),
    )

    # scan_history
    op.create_table(
        "scan_history",
        sa.Column("id", sa.String, primary_key=True),
        sa.Column("user_id", sa.String, sa.ForeignKey("users.id", ondelete="CASCADE")),
        sa.Column("image_url", sa.Text),
        sa.Column("candidates", postgresql.JSONB, server_default="[]"),
        sa.Column("top_scientific_name", sa.String(255)),
        sa.Column("top_common_name", sa.String(255)),
        sa.Column("top_score", sa.Float),
        sa.Column("is_confident", sa.Boolean, server_default=sa.false()),
        sa.Column("needs_better_image", sa.Boolean, server_default=sa.false()),
        sa.Column("scanned_at", sa.DateTime(timezone=True), server_default=sa.func.now()),
    )
    op.create_index("ix_scan_history_user_id", "scan_history", ["user_id"])

    # conversations
    op.create_table(
        "conversations",
        sa.Column("id", sa.String, primary_key=True),
        sa.Column("user_id", sa.String, sa.ForeignKey("users.id", ondelete="CASCADE")),
        sa.Column("plant_id", sa.String, sa.ForeignKey("plants.id", ondelete="SET NULL"), nullable=True),
        sa.Column("title", sa.String(255)),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.func.now()),
        sa.Column("updated_at", sa.DateTime(timezone=True), server_default=sa.func.now()),
    )

    # chat_messages
    op.create_table(
        "chat_messages",
        sa.Column("id", sa.String, primary_key=True),
        sa.Column("conversation_id", sa.String, sa.ForeignKey("conversations.id", ondelete="CASCADE")),
        sa.Column("role", sa.String(20), nullable=False),
        sa.Column("type", sa.String(20), server_default="text"),
        sa.Column("text", sa.Text),
        sa.Column("image_url", sa.Text),
        sa.Column("sources", postgresql.JSONB, server_default="[]"),
        sa.Column("is_uncertain", sa.Boolean, server_default=sa.false()),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.func.now()),
    )
    op.create_index("ix_chat_messages_conversation_id", "chat_messages", ["conversation_id"])

    # user_feedback
    op.create_table(
        "user_feedback",
        sa.Column("id", sa.String, primary_key=True),
        sa.Column("user_id", sa.String, sa.ForeignKey("users.id", ondelete="SET NULL"), nullable=True),
        sa.Column("scan_id", sa.String, sa.ForeignKey("scan_history.id", ondelete="SET NULL"), nullable=True),
        sa.Column("rating", sa.Integer),
        sa.Column("comment", sa.Text),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.func.now()),
    )


def downgrade() -> None:
    op.drop_table("user_feedback")
    op.drop_table("chat_messages")
    op.drop_table("conversations")
    op.drop_table("scan_history")
    op.drop_table("plant_diseases")
    op.drop_table("plant_research_references")
    op.drop_table("plant_edibility")
    op.drop_table("plants")
    op.drop_table("users")
